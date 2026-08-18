import CoreGraphics
import UIKit

enum MockshotExporter {
    enum ExportError: Error {
        case missingFrame
        case pngFailed
    }

    static func export(
        screenshot: UIImage,
        background: BackgroundPreset,
        aspect: ExportAspect,
        shadow: ShadowPreset = .default
    ) throws -> UIImage {
        guard let frame = UIImage(named: "PhoneFrameHD") ?? UIImage(named: "PhoneFrame") else {
            throw ExportError.missingFrame
        }

        if aspect.isCutout {
            return try exportCutout(screenshot: screenshot, frame: frame, shadow: shadow)
        }

        let layout = computeLayout(screenshot: screenshot, aspect: aspect)

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        format.preferredRange = .standard

        let renderer = UIGraphicsImageRenderer(size: layout.canvasSize, format: format)
        return renderer.image { ctx in
            let cg = ctx.cgContext
            let canvasRect = CGRect(origin: .zero, size: layout.canvasSize)
            BackgroundRenderer.draw(background, in: canvasRect, context: cg)
            drawPhone(
                screenshot: screenshot,
                frame: frame,
                origin: layout.phoneOrigin,
                phoneSize: layout.phoneSize,
                shadow: shadow,
                punchShadowSilhouette: false,
                context: cg
            )
        }
    }

    static func pngData(from image: UIImage) throws -> Data {
        guard let data = image.pngData() else { throw ExportError.pngFailed }
        return data
    }

    /// Transparent PNG sized to the phone (plus any drop shadow), then trimmed
    /// to the visible alpha so leftover frame padding is gone.
    private static func exportCutout(
        screenshot: UIImage,
        frame: UIImage,
        shadow: ShadowPreset
    ) throws -> UIImage {
        let layout = computeCutoutLayout(screenshot: screenshot, shadow: shadow)

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        format.preferredRange = .standard

        let renderer = UIGraphicsImageRenderer(size: layout.canvasSize, format: format)
        let rendered = renderer.image { ctx in
            drawPhone(
                screenshot: screenshot,
                frame: frame,
                origin: layout.phoneOrigin,
                phoneSize: layout.phoneSize,
                shadow: shadow,
                punchShadowSilhouette: true,
                context: ctx.cgContext
            )
        }

        return trimmedToOpaquePixels(rendered)
    }

    private struct Layout {
        let canvasSize: CGSize
        let phoneSize: CGSize
        let phoneOrigin: CGPoint
    }

    private static func computeLayout(screenshot: UIImage, aspect: ExportAspect) -> Layout {
        var phone = fittedPhoneSize(for: screenshot)

        let pad = min(phone.width, phone.height) * 0.08
        let contentW = phone.width + pad * 2
        let contentH = phone.height + pad * 2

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
        phone.width *= scale
        phone.height *= scale

        return Layout(
            canvasSize: CGSize(width: canvasW, height: canvasH),
            phoneSize: phone,
            phoneOrigin: CGPoint(
                x: (canvasW - phone.width) / 2,
                y: (canvasH - phone.height) / 2
            )
        )
    }

    private static func computeCutoutLayout(screenshot: UIImage, shadow: ShadowPreset) -> Layout {
        var phone = fittedPhoneSize(for: screenshot)
        let insets = shadowInsets(for: shadow, phoneWidth: phone.width)

        var canvasW = phone.width + insets.left + insets.right
        var canvasH = phone.height + insets.top + insets.bottom
        let scale = min(1, PhoneFrameMetrics.maxExportEdge / max(canvasW, canvasH))
        canvasW = (canvasW * scale).rounded()
        canvasH = (canvasH * scale).rounded()
        phone.width *= scale
        phone.height *= scale

        return Layout(
            canvasSize: CGSize(width: canvasW, height: canvasH),
            phoneSize: phone,
            phoneOrigin: CGPoint(x: insets.left * scale, y: insets.top * scale)
        )
    }

    /// Match screen to screenshot pixels, then 2× oversample for sharp curves.
    private static func fittedPhoneSize(for screenshot: UIImage) -> CGSize {
        let shotW = max(1290, screenshot.size.width * screenshot.scale)
        let shotH = max(2796, screenshot.size.height * screenshot.scale)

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

        return CGSize(width: phoneW, height: phoneH)
    }

    /// Extra canvas so Core Graphics shadows aren't clipped before alpha-trim.
    private static func shadowInsets(for preset: ShadowPreset, phoneWidth: CGFloat) -> UIEdgeInsets {
        switch preset.style {
        case .none:
            return .zero

        case .drop(let layers):
            var insets = UIEdgeInsets.zero
            for layer in layers {
                // Gaussian tail is visually gone by ~3× the blur radius.
                let blur = phoneWidth * layer.blur * 3
                let dx = phoneWidth * layer.x
                let dy = phoneWidth * layer.y
                insets.left = max(insets.left, blur - dx)
                insets.right = max(insets.right, blur + dx)
                insets.top = max(insets.top, blur - dy)
                insets.bottom = max(insets.bottom, blur + dy)
            }
            return insets
        }
    }

    private static func drawPhone(
        screenshot: UIImage,
        frame: UIImage,
        origin: CGPoint,
        phoneSize: CGSize,
        shadow: ShadowPreset,
        punchShadowSilhouette: Bool,
        context: CGContext
    ) {
        let phoneRect = CGRect(origin: origin, size: phoneSize)
        drawPhoneShadow(
            shadow,
            phoneRect: phoneRect,
            punchSilhouette: punchShadowSilhouette,
            context: context
        )

        let screen = PhoneFrameMetrics.screenRect(in: phoneSize)
        let radius = PhoneFrameMetrics.screenCornerRadius(for: screen.width)
        let screenRect = CGRect(
            x: origin.x + screen.minX,
            y: origin.y + screen.minY,
            width: screen.width,
            height: screen.height
        )

        context.saveGState()
        let path = UIBezierPath(roundedRect: screenRect, cornerRadius: radius)
        path.addClip()
        UIColor.black.setFill()
        context.fill(screenRect)

        let pixelW = screenshot.size.width * screenshot.scale
        let pixelH = screenshot.size.height * screenshot.scale
        let nearNative =
            abs(screen.width - pixelW) < 2
            || abs(screen.height - pixelH) < 2
        context.interpolationQuality = nearNative ? .none : .high
        drawCoverTop(image: screenshot, in: screenRect, context: context)
        context.restoreGState()

        context.interpolationQuality = .high
        frame.draw(in: phoneRect)
    }

    /// Casts soft shadows under / from the phone (phone drawing covers any silhouette fill).
    /// For transparent exports, the caster fill is punched out so it can't peek around the frame.
    private static func drawPhoneShadow(
        _ preset: ShadowPreset,
        phoneRect: CGRect,
        punchSilhouette: Bool,
        context: CGContext
    ) {
        switch preset.style {
        case .none:
            return

        case .drop(let layers):
            let corner = PhoneFrameMetrics.deviceCornerRadius(for: phoneRect.width)
            let path = UIBezierPath(roundedRect: phoneRect, cornerRadius: corner)

            for layer in layers {
                context.saveGState()
                context.setShadow(
                    offset: CGSize(
                        width: phoneRect.width * layer.x,
                        height: phoneRect.width * layer.y
                    ),
                    blur: phoneRect.width * layer.blur,
                    color: UIColor.black.withAlphaComponent(layer.opacity).cgColor
                )
                // Opaque fill so Core Graphics casts a full silhouette; phone drawing covers it.
                UIColor.black.setFill()
                path.fill()
                context.restoreGState()
            }

            if punchSilhouette {
                context.saveGState()
                context.setBlendMode(.clear)
                path.fill()
                context.restoreGState()
            }
        }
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

    /// Crops fully transparent margins so the PNG hugs the phone (and shadow).
    private static func trimmedToOpaquePixels(_ image: UIImage, padding: CGFloat = 1) -> UIImage {
        guard let cgImage = image.cgImage,
              let bounds = opaquePixelBounds(of: cgImage, threshold: 2)
        else {
            return image
        }

        let padded = bounds.insetBy(dx: -padding, dy: -padding)
        let crop = padded.intersection(
            CGRect(x: 0, y: 0, width: cgImage.width, height: cgImage.height)
        )
        guard crop.width > 1, crop.height > 1 else { return image }
        if crop == CGRect(x: 0, y: 0, width: cgImage.width, height: cgImage.height) {
            return image
        }

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        format.preferredRange = .standard

        let size = CGSize(width: crop.width, height: crop.height)
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        return renderer.image { _ in
            image.draw(at: CGPoint(x: -crop.minX, y: -crop.minY))
        }
    }

    /// Bounding box of pixels whose alpha is at least `threshold` (0...255).
    private static func opaquePixelBounds(of image: CGImage, threshold: UInt8) -> CGRect? {
        let width = image.width
        let height = image.height
        guard width > 0, height > 0 else { return nil }

        let bytesPerPixel = 4
        let bytesPerRow = width * bytesPerPixel
        var pixels = [UInt8](repeating: 0, count: bytesPerRow * height)
        // BGRA, alpha at byte 3 — the usual little-endian layout on iOS.
        let bitmapInfo =
            CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue

        let drawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let ctx = CGContext(
                data: buffer.baseAddress,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: bytesPerRow,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: bitmapInfo
            ) else {
                return false
            }
            ctx.clear(CGRect(x: 0, y: 0, width: width, height: height))
            ctx.interpolationQuality = .none
            ctx.translateBy(x: 0, y: CGFloat(height))
            ctx.scaleBy(x: 1, y: -1)
            ctx.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { return nil }

        var minX = width
        var minY = height
        var maxX = -1
        var maxY = -1

        for y in 0..<height {
            let row = y * bytesPerRow
            for x in 0..<width where pixels[row + x * bytesPerPixel + 3] >= threshold {
                if x < minX { minX = x }
                if x > maxX { maxX = x }
                if y < minY { minY = y }
                if y > maxY { maxY = y }
            }
        }

        guard maxX >= minX, maxY >= minY else { return nil }
        return CGRect(
            x: minX,
            y: minY,
            width: maxX - minX + 1,
            height: maxY - minY + 1
        )
    }
}
