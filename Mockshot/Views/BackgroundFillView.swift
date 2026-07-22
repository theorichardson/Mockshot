import SwiftUI

/// Renders a solid or soft mesh background.
/// Meshes prefer a pre-rendered bitmap from `BackgroundPreviewCache` so the first
/// pick is a cheap image swap instead of a cold `Canvas` compile.
struct BackgroundFillView: View {
    let preset: BackgroundPreset
    @ObservedObject private var cache = BackgroundPreviewCache.shared

    var body: some View {
        switch preset.style {
        case .solid(let color):
            color
        case .mesh(let mesh):
            if let image = cache.image(for: preset) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .accessibilityHidden(true)
            } else {
                // Instant stand-in until the cache finishes prewarming.
                mesh.base
            }
        }
    }
}

/// Compact circular swatch for the dock menu.
/// Uses a cheap solid/gradient tint — never live mesh drawing — so menus stay responsive.
struct BackgroundSwatch: View {
    let preset: BackgroundPreset

    var body: some View {
        Circle()
            .fill(swatchFill)
            .overlay {
                Circle()
                    .strokeBorder(Color.primary.opacity(0.25), lineWidth: 1)
            }
    }

    private var swatchFill: some ShapeStyle {
        switch preset.style {
        case .solid(let color):
            return AnyShapeStyle(color)
        case .mesh(let mesh):
            return AnyShapeStyle(
                LinearGradient(
                    colors: [mesh.swatch, mesh.base],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
    }
}

/// Mini phone-on-plate indicating shadow style for dock menus.
struct ShadowSwatch: View {
    let preset: ShadowPreset

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let phoneW = side * 0.42
            let phoneH = phoneW * 1.55
            let radius = phoneW * 0.22

            ZStack {
                Circle()
                    .fill(Color(white: 0.94))

                shadowGlyph(side: side, phoneW: phoneW, phoneH: phoneH, radius: radius)

                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Color(white: 0.28))
                    .frame(width: phoneW, height: phoneH)
                    .offset(y: preset.isEnabled ? phoneOffset(side: side) : 0)

                if !preset.isEnabled {
                    Capsule()
                        .fill(Color.primary.opacity(0.35))
                        .frame(width: side * 0.55, height: 1.5)
                        .rotationEffect(.degrees(-32))
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .overlay {
            Circle()
                .strokeBorder(Color.primary.opacity(0.25), lineWidth: 1)
        }
    }

    private func phoneOffset(side: CGFloat) -> CGFloat {
        switch preset.style {
        case .ground: return -side * 0.08
        case .drop: return -side * 0.04
        case .none: return 0
        }
    }

    @ViewBuilder
    private func shadowGlyph(side: CGFloat, phoneW: CGFloat, phoneH: CGFloat, radius: CGFloat) -> some View {
        switch preset.style {
        case .none:
            EmptyView()
        case .ground:
            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [
                            .black.opacity(preset.swatchOpacity),
                            .black.opacity(preset.swatchOpacity * 0.45),
                            .black.opacity(0),
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: phoneW * 0.6
                    )
                )
                .frame(width: phoneW * 1.2, height: phoneH * 0.22)
                .blur(radius: side * 0.05)
                .offset(y: side * 0.28)
        case .drop:
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(Color.black.opacity(preset.swatchOpacity))
                .frame(width: phoneW, height: phoneH)
                .blur(radius: side * (preset.id == "Float" ? 0.16 : 0.07))
                .offset(y: side * (preset.id == "Float" ? 0.2 : 0.12))
        }
    }
}
