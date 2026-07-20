import ImageIO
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
    /// Longest edge kept for preview + export. Native phone screenshots fit under this;
    /// camera photos are downsampled so decode/display stay snappy.
    private static let maxPixelDimension: CGFloat = 3200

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
            downsample(data: data, maxPixelSize: maxPixelDimension)?.normalizedUp()
        }.value
    }

    /// Fast ImageIO thumbnail decode — avoids full-buffer UIImage(data:) on huge assets.
    private static func downsample(data: Data, maxPixelSize: CGFloat) -> UIImage? {
        let sourceOptions = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithData(data as CFData, sourceOptions) else {
            return UIImage(data: data)
        }

        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
        ]

        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return UIImage(data: data)
        }
        return UIImage(cgImage: cgImage)
    }
}

extension UIImage {
    /// Fix EXIF orientation so screenshots land upright in Core Graphics export.
    func normalizedUp() -> UIImage {
        guard imageOrientation != .up else { return self }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        return renderer.image { _ in
            draw(in: CGRect(origin: .zero, size: size))
        }
    }
}
