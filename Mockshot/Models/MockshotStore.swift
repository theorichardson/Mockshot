import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

@MainActor
final class MockshotStore: ObservableObject {
    @Published var screenshot: UIImage?
    @Published var background: BackgroundPreset = .default
    @Published var aspect: ExportAspect = .default
    @Published var isExporting = false
    @Published var toastMessage: String?
    @Published var shareItem: SharePayload?

    private var toastTask: Task<Void, Never>?

    var hasScreenshot: Bool { screenshot != nil }

    func setScreenshot(_ image: UIImage?) {
        withTransaction(Transaction(animation: .easeOut(duration: 0.18))) {
            screenshot = image
        }
        if image != nil {
            showToast("Screenshot added")
        }
    }

    func clear() {
        screenshot = nil
        showToast("Cleared")
    }

    func export() {
        guard let screenshot, !isExporting else { return }
        isExporting = true
        showToast("Exporting...")

        let shot = screenshot
        let bg = background.uiColor
        let ratio = aspect

        Task.detached(priority: .userInitiated) {
            do {
                let image = try MockshotExporter.export(
                    screenshot: shot,
                    background: bg,
                    aspect: ratio
                )
                let data = try MockshotExporter.pngData(from: image)
                let name = "mockup-\(ratio.rawValue.replacingOccurrences(of: ":", with: "x"))-\(Int(image.size.width))x\(Int(image.size.height)).png"
                await MainActor.run {
                    self.isExporting = false
                    self.shareItem = SharePayload(filename: name, data: data, preview: image)
                    self.showToast("Ready to share")
                }
            } catch {
                await MainActor.run {
                    self.isExporting = false
                    self.showToast("Export failed")
                }
            }
        }
    }

    func showToast(_ message: String) {
        toastTask?.cancel()
        toastMessage = message
        toastTask = Task {
            try? await Task.sleep(nanoseconds: 1_600_000_000)
            guard !Task.isCancelled else { return }
            toastMessage = nil
        }
    }
}

struct SharePayload: Identifiable {
    let id = UUID()
    let filename: String
    let data: Data
    let preview: UIImage

    var fileURL: URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        try? data.write(to: url, options: .atomic)
        return url
    }
}
