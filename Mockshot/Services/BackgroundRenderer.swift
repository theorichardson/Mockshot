import CoreGraphics
import SwiftUI
import UIKit

/// Shared solid / mesh bloom drawing used by export and the preview image cache.
enum BackgroundRenderer {
    static func draw(_ preset: BackgroundPreset, in rect: CGRect, context: CGContext) {
        switch preset.style {
        case .solid(let color):
            UIColor(color).setFill()
            context.fill(rect)

        case .mesh(let mesh):
            UIColor(mesh.base).setFill()
            context.fill(rect)

            let span = max(rect.width, rect.height)
            for glow in mesh.glows {
                let center = CGPoint(
                    x: rect.minX + glow.x * rect.width,
                    y: rect.minY + glow.y * rect.height
                )
                drawSoftGlow(
                    color: UIColor(glow.color),
                    center: center,
                    radius: span * glow.radius,
                    in: context
                )
            }
        }
    }

    /// Rasterize a preset for the live preview. Meshes become a cheap `UIImage` swap.
    static func previewImage(for preset: BackgroundPreset, size: CGSize, scale: CGFloat = 2) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = true
        format.preferredRange = .standard

        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        return renderer.image { ctx in
            draw(preset, in: CGRect(origin: .zero, size: size), context: ctx.cgContext)
        }
    }

    private static func drawSoftGlow(
        color: UIColor,
        center: CGPoint,
        radius: CGFloat,
        in context: CGContext
    ) {
        let colors = [
            color.withAlphaComponent(0.82).cgColor,
            color.withAlphaComponent(0.42).cgColor,
            color.withAlphaComponent(0).cgColor,
        ] as CFArray
        let locations: [CGFloat] = [0, 0.45, 1]
        guard let gradient = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: colors,
            locations: locations
        ) else { return }

        context.saveGState()
        context.drawRadialGradient(
            gradient,
            startCenter: center,
            startRadius: 0,
            endCenter: center,
            endRadius: radius,
            options: [.drawsAfterEndLocation]
        )
        context.restoreGState()
    }
}

/// Pre-renders mesh backgrounds so the first menu pick is a bitmap swap, not a cold Canvas compile.
@MainActor
final class BackgroundPreviewCache: ObservableObject {
    static let shared = BackgroundPreviewCache()

    @Published private(set) var images: [String: UIImage] = [:]

    private var prewarmTask: Task<Void, Never>?
    private let previewSize = CGSize(width: 512, height: 512)

    func image(for preset: BackgroundPreset) -> UIImage? {
        images[preset.id]
    }

    func prewarmIfNeeded() {
        guard prewarmTask == nil, images.count < BackgroundPreset.meshes.count else { return }
        prewarmTask = Task(priority: .utility) { @MainActor in
            // Spread work across frames so launch stays responsive.
            for preset in BackgroundPreset.meshes {
                guard !Task.isCancelled else { return }
                if images[preset.id] == nil {
                    images[preset.id] = BackgroundRenderer.previewImage(
                        for: preset,
                        size: previewSize
                    )
                }
                await Task.yield()
            }
        }
    }
}
