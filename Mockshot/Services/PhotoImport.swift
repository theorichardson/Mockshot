import PhotosUI
import SwiftUI

struct PhotoImportButton<Label: View>: View {
    var maxSelection: Int = 1
    let onImages: ([UIImage]) -> Void
    @ViewBuilder let label: () -> Label

    @State private var items: [PhotosPickerItem] = []
    @State private var isLoading = false

    var body: some View {
        PhotosPicker(
            selection: $items,
            maxSelectionCount: maxSelection,
            matching: .images,
            photoLibrary: .shared()
        ) {
            label()
                .opacity(isLoading ? 0.55 : 1)
        }
        .disabled(isLoading)
        .onChange(of: items) { _, newItems in
            guard !newItems.isEmpty else { return }
            Task { await load(newItems) }
        }
    }

    private func load(_ newItems: [PhotosPickerItem]) async {
        isLoading = true
        defer {
            isLoading = false
            items = []
        }

        var images: [UIImage] = []
        for item in newItems.prefix(maxSelection) {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                images.append(image.normalizedUp())
            }
        }
        if !images.isEmpty {
            onImages(images)
        }
    }
}

extension UIImage {
    func normalizedUp() -> UIImage {
        guard imageOrientation != .up else { return self }
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = false
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        return renderer.image { _ in
            draw(in: CGRect(origin: .zero, size: size))
        }
    }
}
