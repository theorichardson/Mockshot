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
