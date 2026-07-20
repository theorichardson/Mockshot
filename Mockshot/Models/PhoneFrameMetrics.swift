import CoreGraphics
import Foundation

/// Geometry for the iPhone 17 Pro Max silver portrait frame (1470×3000).
/// Screen hole and Dynamic Island measured from the artwork.
enum PhoneFrameMetrics {
    /// Slight tuck under the bezel so screenshots don't show hairline gaps.
    static let screenX: CGFloat = 0.04966
    static let screenY: CGFloat = 0.02133
    static let screenWidth: CGFloat = 0.90068
    static let screenHeight: CGFloat = 0.95733
    /// Circular corner radius as a fraction of screen width.
    static let screenCornerRadiusFraction: CGFloat = 0.1462

    static let islandWidth: CGFloat = 0.24762
    /// Bottom edge of the Dynamic Island as a fraction of frame height.
    static let islandBottom: CGFloat = 0.07233

    static let aspectRatio: CGFloat = 3000.0 / 1470.0
    static let nativeFrameWidth: CGFloat = 1470
    static let nativeFrameHeight: CGFloat = 3000
    static let maxExportEdge: CGFloat = 8192

    static func screenRect(in phoneSize: CGSize) -> CGRect {
        CGRect(
            x: phoneSize.width * screenX,
            y: phoneSize.height * screenY,
            width: phoneSize.width * screenWidth,
            height: phoneSize.height * screenHeight
        )
    }

    static func screenCornerRadius(for screenWidth: CGFloat) -> CGFloat {
        screenWidth * screenCornerRadiusFraction
    }

    /// Covers the transparent forehead strip and island so chrome draws on top cleanly.
    static func islandMaskRect(in phoneSize: CGSize) -> CGRect {
        let width = phoneSize.width * islandWidth
        let top = phoneSize.height * screenY
        let bottom = phoneSize.height * islandBottom
        return CGRect(
            x: (phoneSize.width - width) / 2,
            y: top,
            width: width,
            height: max(0, bottom - top)
        )
    }
}
