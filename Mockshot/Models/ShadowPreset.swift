import SwiftUI

/// Soft drop-shadow looks for the phone. Lengths are fractions of phone width
/// so preview and export stay matched across canvas sizes.
struct ShadowPreset: Identifiable, Hashable {
    let id: String
    let style: Style

    enum Style: Hashable {
        case none
        /// Layered elliptical pools under the phone (standing on a surface) —
        /// a tight contact core blended with a wide, soft ambient halo.
        case ground([Ground])
        /// Layered drop shadow — contact, core, and ambient passes stacked for
        /// a soft, physically-graded falloff instead of a single flat blur.
        case drop([Layer])
    }

    struct Ground: Hashable {
        let opacity: Double
        /// Ellipse width as a fraction of phone width.
        let width: CGFloat
        /// Ellipse height as a fraction of phone width.
        let height: CGFloat
        /// Blur as a fraction of phone width.
        let blur: CGFloat
        /// Vertical offset of the ellipse center from the phone’s bottom edge
        /// (fraction of phone width; positive = further below).
        let y: CGFloat
    }

    struct Layer: Hashable {
        let opacity: Double
        let blur: CGFloat
        let x: CGFloat
        let y: CGFloat
    }

    var isEnabled: Bool {
        switch style {
        case .none: return false
        case .ground, .drop: return true
        }
    }

    /// Representative opacity for menu swatches.
    var swatchOpacity: Double {
        switch style {
        case .none:
            return 0
        case .ground(let layers):
            return min(0.8, (layers.map(\.opacity).max() ?? 0) * 1.15)
        case .drop(let layers):
            return min(0.8, (layers.map(\.opacity).max() ?? 0) * 1.15)
        }
    }

    static let all: [ShadowPreset] = [
        .none,
        .surface,
        .crisp,
        .float,
    ]

    static let `default` = crisp

    static let none = ShadowPreset(id: "None", style: .none)

    /// Dark pool below — phone resting on a surface. A tight contact core
    /// grounds the device while a wide, soft halo gives it studio-shot depth.
    /// Wide and deep enough that it reads as a real pool spreading out from
    /// under the phone, not a thin sliver hugging the bottom edge.
    static let surface = ShadowPreset(
        id: "Surface",
        style: .ground([
            .init(opacity: 0.52, width: 0.72, height: 0.075, blur: 0.018, y: 0.010),
            .init(opacity: 0.36, width: 1.05, height: 0.16, blur: 0.06, y: 0.028),
            .init(opacity: 0.18, width: 1.6, height: 0.36, blur: 0.14, y: 0.065),
        ])
    )

    /// Tight, clear drop — close and defined, like a product shot lit from
    /// above. Contact + core + a whisper of ambient falloff.
    static let crisp = ShadowPreset(
        id: "Crisp",
        style: .drop([
            .init(opacity: 0.42, blur: 0.016, x: 0, y: 0.010),
            .init(opacity: 0.26, blur: 0.045, x: 0, y: 0.024),
            .init(opacity: 0.14, blur: 0.10, x: 0, y: 0.048),
        ])
    )

    /// High float — soft and clearly lifted, with the shadow kicked off to
    /// one side like a hero shot lit from an angle, and a darker contact
    /// pass right under the phone so it doesn't wash out into subtlety.
    static let float = ShadowPreset(
        id: "Float",
        style: .drop([
            .init(opacity: 0.34, blur: 0.026, x: 0.014, y: 0.018),
            .init(opacity: 0.30, blur: 0.10, x: 0.05, y: 0.06),
            .init(opacity: 0.28, blur: 0.26, x: 0.11, y: 0.14),
        ])
    )
}

extension View {
    /// Applies any number of stacked drop-shadow layers sized to the laid-out
    /// phone width. Layers are drawn in order, so put the tight contact pass
    /// first and the widest ambient pass last for a natural falloff.
    @ViewBuilder
    func phoneDropShadow(_ layers: [ShadowPreset.Layer], phoneWidth: CGFloat) -> some View {
        if layers.isEmpty {
            self
        } else {
            layers.reduce(AnyView(self)) { view, layer in
                AnyView(
                    view.shadow(
                        color: .black.opacity(layer.opacity),
                        radius: phoneWidth * layer.blur,
                        x: phoneWidth * layer.x,
                        y: phoneWidth * layer.y
                    )
                )
            }
        }
    }
}
