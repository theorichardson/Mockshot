import SwiftUI

/// Soft drop-shadow looks for the phone. Lengths are fractions of phone width
/// so preview and export stay matched across canvas sizes.
struct ShadowPreset: Identifiable, Hashable {
    let id: String
    let style: Style

    enum Style: Hashable {
        case none
        /// Layered drop shadow — contact, core, and ambient passes stacked for
        /// a soft, physically-graded falloff instead of a single flat blur.
        case drop([Layer])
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
        case .drop: return true
        }
    }

    /// Representative opacity for menu swatches.
    var swatchOpacity: Double {
        switch style {
        case .none:
            return 0
        case .drop(let layers):
            return min(0.8, (layers.map(\.opacity).max() ?? 0) * 1.15)
        }
    }

    static let all: [ShadowPreset] = [
        .none,
        .crisp,
        .float,
    ]

    static let `default` = none

    static let none = ShadowPreset(id: "None", style: .none)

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
    /// the left like a hero shot lit from an angle, a darker contact pass
    /// right under the phone so it doesn't wash out, and a bigger overall
    /// spread than a straight-down drop.
    static let float = ShadowPreset(
        id: "Float",
        style: .drop([
            .init(opacity: 0.42, blur: 0.032, x: -0.022, y: 0.020),
            .init(opacity: 0.34, blur: 0.13, x: -0.075, y: 0.07),
            .init(opacity: 0.30, blur: 0.32, x: -0.16, y: 0.16),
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
