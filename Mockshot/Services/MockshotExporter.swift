import CoreGraphics
import UIKit

enum MockshotExporter {
    enum ExportError: Error {
        case missingFrame
        case pngFailed
    }

    static func export(
        screenshot: UIImage,
        background: UIColor,
        aspect: ExportAspect
    ) throws -> UIImage {
        guard let frame = UIImage(named: "PhoneFrameHD") ?? UIImage(named: "PhoneFrame") else {
            throw ExportError.missingFrame
        }

        let layout = computeLayout(screenshot: screenshot, aspect: aspect)

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        format.preferredRange = .standard

        let renderer = UIGraphicsImageRenderer(size: layout.canvasSize, format: format)
        return renderer.image { ctx in
            let cg = ctx.cgContext
            background.setFill()
            cg.fill(CGRect(origin: .zero, size: layout.canvasSize))

            let origin = layout.phoneOrigin
            let phoneSize = layout.phoneSize
            let screen = PhoneFrameMetrics.screenRect(in: phoneSize)
            let radius = PhoneFrameMetrics.screenCornerRadius(for: screen.width)

            cg.saveGState()
            let path = UIBezierPath(
                roundedRect: CGRect(
                    x: origin.x + screen.minX,
                    y: origin.y + screen.minY,
                    width: screen.width,
                    height: screen.height
                ),
                cornerRadius: radius
            )
            path.addClip()
            UIColor.black.setFill()
            cg.fill(CGRect(
                x: origin.x + screen.minX,
                y: origin.y + screen.minY,
                width: screen.width,
                height: screen.height
            ))

            let pixelW = screenshot.size.width * screenshot.scale
            let pixelH = screenshot.size.height * screenshot.scale
            let nearNative =
                abs(screen.width - pixelW) < 2
                || abs(screen.height - pixelH) < 2
            cg.interpolationQuality = nearNative ? .none : .high
            drawCoverTop(
                image: screenshot,
                in: CGRect(
                    x: origin.x + screen.minX,
                    y: origin.y + screen.minY,
                    width: screen.width,
                    height: screen.height
                ),
                context: cg
            )
            cg.restoreGState()

            let island = PhoneFrameMetrics.islandMaskRect(in: phoneSize)
            let islandRect = CGRect(
                x: origin.x + island.minX,
                y: origin.y + island.minY,
                width: island.width,
                height: island.height
            )
            UIColor.black.setFill()
            UIBezierPath(roundedRect: islandRect, cornerRadius: island.height / 2).fill()

            cg.interpolationQuality = .high
            frame.draw(in: CGRect(origin: origin, size: phoneSize))
        }
    }

    static func pngData(from image: UIImage) throws -> Data {
        guard let data = image.pngData() else { throw ExportError.pngFailed }
        return data
    }

    private struct Layout {
        let canvasSize: CGSize
        let phoneSize: CGSize
        let phoneOrigin: CGPoint
    }

    private static func computeLayout(screenshot: UIImage, aspect: ExportAspect) -> Layout {
        let shotW = max(1290, screenshot.size.width * screenshot.scale)
        let shotH = max(2796, screenshot.size.height * screenshot.scale)

        // Match screen to screenshot pixels, then 2× oversample for sharp curves.
        let screenW = max(shotW, (shotH * (9.0 / 19.5)).rounded())
        let screenH = (screenW * (19.5 / 9.0)).rounded()
        let oversample: CGFloat = 2

        var phoneW = (screenW * oversample) / PhoneFrameMetrics.screenWidth
        var phoneH = phoneW * PhoneFrameMetrics.aspectRatio
        let phoneHFromScreen = (screenH * oversample) / PhoneFrameMetrics.screenHeight
        if phoneHFromScreen > phoneH {
            phoneH = phoneHFromScreen
            phoneW = phoneH / PhoneFrameMetrics.aspectRatio
        }

        if phoneW > PhoneFrameMetrics.nativeFrameWidth {
            let s = PhoneFrameMetrics.nativeFrameWidth / phoneW
            phoneW *= s
            phoneH *= s
        }

        let pad = min(phoneW, phoneH) * 0.08
        let contentW = phoneW + pad * 2
        let contentH = phoneH + pad * 2

        var canvasW: CGFloat
        var canvasH: CGFloat
        let target = aspect.width / aspect.height
        if contentW / contentH > target {
            canvasW = contentW
            canvasH = (canvasW * aspect.height) / aspect.width
        } else {
            canvasH = contentH
            canvasW = (canvasH * aspect.width) / aspect.height
        }

        let scale = min(1, PhoneFrameMetrics.maxExportEdge / max(canvasW, canvasH))
        canvasW = (canvasW * scale).rounded()
        canvasH = (canvasH * scale).rounded()
        phoneW *= scale
        phoneH *= scale

        return Layout(
            canvasSize: CGSize(width: canvasW, height: canvasH),
            phoneSize: CGSize(width: phoneW, height: phoneH),
            phoneOrigin: CGPoint(
                x: (canvasW - phoneW) / 2,
                y: (canvasH - phoneH) / 2
            )
        )
    }

    /// Aspect-fill, top-aligned (App Store-style crop).
    private static func drawCoverTop(image: UIImage, in rect: CGRect, context: CGContext) {
        guard let cgImage = image.cgImage else {
            image.draw(in: rect)
            return
        }

        let imageSize = CGSize(width: CGFloat(cgImage.width), height: CGFloat(cgImage.height))
        let imageAspect = imageSize.width / imageSize.height
        let rectAspect = rect.width / rect.height

        var src = CGRect(origin: .zero, size: imageSize)
        if imageAspect > rectAspect {
            let newWidth = imageSize.height * rectAspect
            src.origin.x = (imageSize.width - newWidth) / 2
            src.size.width = newWidth
        } else {
            let newHeight = imageSize.width / rectAspect
            src.origin.y = 0
            src.size.height = newHeight
        }

        context.saveGState()
        context.translateBy(x: rect.minX, y: rect.maxY)
        context.scaleBy(x: 1, y: -1)
        if let cropped = cgImage.cropping(to: src) {
            context.draw(cropped, in: CGRect(origin: .zero, size: rect.size))
        }
        context.restoreGState()
    }
}
