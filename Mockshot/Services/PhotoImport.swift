import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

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
            // Drop selection immediately so the picker sheet can dismiss.
            let pending = Array(newItems.prefix(maxSelection))
            items = []
            Task { await load(pending) }
        }
    }

    @MainActor
    private func load(_ pending: [PhotosPickerItem]) async {
        isLoading = true
        defer { isLoading = false }

        let images = await PhotoImporter.loadImages(from: pending)
        guard !images.isEmpty else { return }
        onImages(images)
    }
}

enum PhotoImporter {
    static func loadImages(from items: [PhotosPickerItem]) async -> [UIImage] {
        var images: [UIImage] = []
        images.reserveCapacity(items.count)

        for item in items {
            if let image = await loadImage(from: item) {
                images.append(image)
            }
        }
        return images
    }

    private static func loadImage(from item: PhotosPickerItem) async -> UIImage? {
        guard let data = try? await item.loadTransferable(type: Data.self) else { return nil }
        return await Task.detached(priority: .userInitiated) {
            SharedInbox.decodeImage(data: data)
        }.value
    }
}
