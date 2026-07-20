import UIKit
import UniformTypeIdentifiers

/// Share extension entry point: accepts one image from Photos (or elsewhere),
/// stashes it in the App Group inbox, then opens the main Mockshot app.
final class ShareViewController: UIViewController {
    private let statusLabel = UILabel()
    private var didStart = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        statusLabel.text = "Opening Mockshot…"
        statusLabel.font = .preferredFont(forTextStyle: .body)
        statusLabel.textColor = .secondaryLabel
        statusLabel.textAlignment = .center
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(statusLabel)

        NSLayoutConstraint.activate([
            statusLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            statusLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            statusLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.layoutMarginsGuide.leadingAnchor),
            statusLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.layoutMarginsGuide.trailingAnchor),
        ])
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !didStart else { return }
        didStart = true
        Task { await processShare() }
    }

    private func processShare() async {
        do {
            let data = try await loadSharedImageData()
            try SharedInbox.writePendingImageData(data)
            openHostApp()
            // Give the host a brief moment to receive the URL before we tear down.
            try? await Task.sleep(nanoseconds: 250_000_000)
            extensionContext?.completeRequest(returningItems: nil, completionHandler: nil)
        } catch {
            statusLabel.text = "Couldn't share this image"
            try? await Task.sleep(nanoseconds: 900_000_000)
            extensionContext?.cancelRequest(withError: error)
        }
    }

    private func loadSharedImageData() async throws -> Data {
        guard let item = extensionContext?.inputItems.first as? NSExtensionItem,
              let provider = item.attachments?.first(where: {
                  $0.hasItemConformingToTypeIdentifier(UTType.image.identifier)
              })
        else {
            throw ShareError.noImage
        }

        if let data = try? await loadDataRepresentation(from: provider) {
            return data
        }
        return try await loadItemData(from: provider)
    }

    private func loadDataRepresentation(from provider: NSItemProvider) async throws -> Data {
        try await withCheckedThrowingContinuation { continuation in
            provider.loadDataRepresentation(forTypeIdentifier: UTType.image.identifier) { data, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                guard let data, !data.isEmpty else {
                    continuation.resume(throwing: ShareError.noImage)
                    return
                }
                continuation.resume(returning: data)
            }
        }
    }

    private func loadItemData(from provider: NSItemProvider) async throws -> Data {
        try await withCheckedThrowingContinuation { continuation in
            provider.loadItem(forTypeIdentifier: UTType.image.identifier, options: nil) { item, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }

                if let data = item as? Data, !data.isEmpty {
                    continuation.resume(returning: data)
                    return
                }
                if let url = item as? URL, let data = try? Data(contentsOf: url), !data.isEmpty {
                    continuation.resume(returning: data)
                    return
                }
                if let image = item as? UIImage, let data = image.pngData(), !data.isEmpty {
                    continuation.resume(returning: data)
                    return
                }

                continuation.resume(throwing: ShareError.noImage)
            }
        }
    }

    /// Opens the containing app via its custom URL scheme.
    /// Share extensions often can't rely on `extensionContext.open`, so use the responder chain.
    private func openHostApp() {
        let url = SharedInbox.importURL

        var responder: UIResponder? = self
        let openSelector = sel_registerName("openURL:")
        while let current = responder {
            if current.responds(to: openSelector) {
                _ = current.perform(openSelector, with: url)
                return
            }
            responder = current.next
        }

        extensionContext?.open(url, completionHandler: nil)
    }

    private enum ShareError: Error {
        case noImage
    }
}
