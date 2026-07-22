import CoreGraphics
import Foundation

/// Geometry for the iPhone 17 Pro Max silver portrait frame (1470×3000).
/// Screen hole measured from the artwork. Dynamic Island comes from the PNG itself.
enum PhoneFrameMetrics {
    /// Slight tuck under the bezel so screenshots don't show hairline gaps.
    static let screenX: CGFloat = 0.04966
    static let screenY: CGFloat = 0.02133
    static let screenWidth: CGFloat = 0.90068
    static let screenHeight: CGFloat = 0.95733
    /// Circular corner radius as a fraction of screen width.
    static let screenCornerRadiusFraction: CGFloat = 0.1462
    /// Outer device corner radius as a fraction of phone width (for cast shadows).
    static let deviceCornerRadiusFraction: CGFloat = 0.215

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

    static func deviceCornerRadius(for phoneWidth: CGFloat) -> CGFloat {
        phoneWidth * deviceCornerRadiusFraction
    }
}
