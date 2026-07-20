import ImageIO
import UIKit
import UniformTypeIdentifiers

/// App Group mailbox used by the Share extension to hand images to the main app.
enum SharedInbox {
    static let appGroupID = "group.com.theodorerichardson.mockshot"
    static let urlScheme = "mockshot"
    static let importHost = "import"
    static let pendingFilename = "pending-share.png"

    /// Longest edge kept for preview + export. Matches main-app import sizing.
    private static let maxPixelDimension: CGFloat = 3200

    static var importURL: URL {
        URL(string: "\(urlScheme)://\(importHost)")!
    }

    static var containerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID)
    }

    static var pendingURL: URL? {
        containerURL?.appendingPathComponent(pendingFilename)
    }

    static func writePendingImageData(_ data: Data) throws {
        guard let url = pendingURL else {
            throw InboxError.containerUnavailable
        }
        try data.write(to: url, options: .atomic)
    }

    /// Reads, decodes, and deletes any pending shared screenshot.
    static func consumePendingImage() -> UIImage? {
        guard let url = pendingURL,
              FileManager.default.fileExists(atPath: url.path)
        else { return nil }

        defer { try? FileManager.default.removeItem(at: url) }

        guard let data = try? Data(contentsOf: url) else { return nil }
        return decodeImage(data: data)
    }

    static func hasPendingImage() -> Bool {
        guard let url = pendingURL else { return false }
        return FileManager.default.fileExists(atPath: url.path)
    }

    static func decodeImage(data: Data) -> UIImage? {
        downsample(data: data, maxPixelSize: maxPixelDimension)?.normalizedUp()
    }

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

    enum InboxError: Error {
        case containerUnavailable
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
