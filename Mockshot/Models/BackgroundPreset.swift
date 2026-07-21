import SwiftUI

struct BackgroundPreset: Identifiable, Hashable {
    let id: String
    let style: Style

    enum Style: Hashable {
        case solid(Color)
        case mesh(MeshSpec)
    }

    /// Representative tint for menus / accessibility when a full mesh can’t be shown.
    var swatchColor: Color {
        switch style {
        case .solid(let color):
            return color
        case .mesh(let mesh):
            return mesh.swatch
        }
    }

    static let all: [BackgroundPreset] = solids + meshes

    static let solids: [BackgroundPreset] = [
        .init(id: "Soft Gray", style: .solid(Color(hex: 0xE8E9EB))),
        .init(id: "White", style: .solid(Color(hex: 0xFFFFFF))),
        .init(id: "Black", style: .solid(Color(hex: 0x0A0A0A))),
    ]

    /// Soft scattered blooms on a base — mesh vibe without warping the canvas shape.
    static let meshes: [BackgroundPreset] = [
        .init(id: "Dawn Mist", style: .mesh(.dawnMist)),
        .init(id: "Porcelain", style: .mesh(.porcelain)),
        .init(id: "Silver Haze", style: .mesh(.silverHaze)),
        .init(id: "Horizon", style: .mesh(.horizon)),
        .init(id: "Ember Dusk", style: .mesh(.emberDusk)),
        .init(id: "Void Glow", style: .mesh(.voidGlow)),
        .init(id: "Aurora", style: .mesh(.aurora)),
        .init(id: "Nocturne", style: .mesh(.nocturne)),
    ]

    static let `default` = solids[0]
}

/// A soft color bloom. Centers are normalized (0...1); radius is a fraction of the longer canvas edge.
struct MeshGlow: Hashable {
    let x: CGFloat
    let y: CGFloat
    let radius: CGFloat
    let color: Color
}

/// Irregular soft-glow wash. Always drawn inside a fixed rectangle (never MeshGradient geometry).
struct MeshSpec: Hashable {
    let base: Color
    let swatch: Color
    let glows: [MeshGlow]

    static let dawnMist = MeshSpec(
        base: Color(hex: 0xF2E6EC),
        swatch: Color(hex: 0xE8C8F0),
        glows: [
            .init(x: 0.12, y: 0.18, radius: 0.72, color: Color(hex: 0xFFC9A8)),
            .init(x: 0.78, y: 0.22, radius: 0.68, color: Color(hex: 0xB8D4F5)),
            .init(x: 0.48, y: 0.55, radius: 0.80, color: Color(hex: 0xF5B8D4)),
            .init(x: 0.22, y: 0.82, radius: 0.60, color: Color(hex: 0xE8C8F0)),
            .init(x: 0.88, y: 0.78, radius: 0.55, color: Color(hex: 0x9EBEF0)),
        ]
    )

    static let porcelain = MeshSpec(
        base: Color(hex: 0xF5F0F5),
        swatch: Color(hex: 0xE8E0F5),
        glows: [
            .init(x: 0.20, y: 0.25, radius: 0.70, color: Color(hex: 0xF8D0D0)),
            .init(x: 0.82, y: 0.30, radius: 0.65, color: Color(hex: 0xB0CCF0)),
            .init(x: 0.55, y: 0.48, radius: 0.75, color: Color(hex: 0xE8E0F5)),
            .init(x: 0.30, y: 0.85, radius: 0.58, color: Color(hex: 0xF0C8E0)),
            .init(x: 0.75, y: 0.80, radius: 0.62, color: Color(hex: 0xC8DCF5)),
        ]
    )

    static let silverHaze = MeshSpec(
        base: Color(hex: 0xD0D6DE),
        swatch: Color(hex: 0xB8C4D4),
        glows: [
            .init(x: 0.18, y: 0.20, radius: 0.68, color: Color(hex: 0xF0F2F5)),
            .init(x: 0.75, y: 0.28, radius: 0.72, color: Color(hex: 0x8A9AAE)),
            .init(x: 0.42, y: 0.58, radius: 0.78, color: Color(hex: 0xDCE2EA)),
            .init(x: 0.15, y: 0.82, radius: 0.55, color: Color(hex: 0xA8B4C4)),
            .init(x: 0.88, y: 0.75, radius: 0.60, color: Color(hex: 0xE4E8EC)),
        ]
    )

    static let horizon = MeshSpec(
        base: Color(hex: 0xD8C0D0),
        swatch: Color(hex: 0xD8B0D0),
        glows: [
            .init(x: 0.15, y: 0.15, radius: 0.70, color: Color(hex: 0xFFD4B8)),
            .init(x: 0.55, y: 0.28, radius: 0.75, color: Color(hex: 0xF0A8B8)),
            .init(x: 0.88, y: 0.35, radius: 0.62, color: Color(hex: 0xC8A8D8)),
            .init(x: 0.28, y: 0.72, radius: 0.68, color: Color(hex: 0xD8B0D0)),
            .init(x: 0.78, y: 0.85, radius: 0.72, color: Color(hex: 0x78A0D0)),
        ]
    )

    static let emberDusk = MeshSpec(
        base: Color(hex: 0x1A1018),
        swatch: Color(hex: 0x5A2830),
        glows: [
            .init(x: 0.22, y: 0.25, radius: 0.70, color: Color(hex: 0x6A3028)),
            .init(x: 0.72, y: 0.20, radius: 0.58, color: Color(hex: 0x5A2830)),
            .init(x: 0.45, y: 0.52, radius: 0.78, color: Color(hex: 0x3A1828)),
            .init(x: 0.18, y: 0.80, radius: 0.60, color: Color(hex: 0x4A2030)),
            .init(x: 0.85, y: 0.70, radius: 0.65, color: Color(hex: 0x2A2040)),
        ]
    )

    static let voidGlow = MeshSpec(
        base: Color(hex: 0x0A0A12),
        swatch: Color(hex: 0x4A3880),
        glows: [
            .init(x: 0.28, y: 0.30, radius: 0.72, color: Color(hex: 0x3A2040)),
            .init(x: 0.75, y: 0.25, radius: 0.60, color: Color(hex: 0x2A2848)),
            .init(x: 0.52, y: 0.55, radius: 0.82, color: Color(hex: 0x4A3880)),
            .init(x: 0.20, y: 0.78, radius: 0.55, color: Color(hex: 0x302050)),
            .init(x: 0.85, y: 0.80, radius: 0.62, color: Color(hex: 0x182848)),
        ]
    )

    static let aurora = MeshSpec(
        base: Color(hex: 0x0C1418),
        swatch: Color(hex: 0x3A2870),
        glows: [
            .init(x: 0.20, y: 0.22, radius: 0.68, color: Color(hex: 0x206048)),
            .init(x: 0.78, y: 0.28, radius: 0.70, color: Color(hex: 0x182850)),
            .init(x: 0.48, y: 0.50, radius: 0.80, color: Color(hex: 0x3A2870)),
            .init(x: 0.25, y: 0.82, radius: 0.58, color: Color(hex: 0x1A4840)),
            .init(x: 0.82, y: 0.75, radius: 0.64, color: Color(hex: 0x184868)),
        ]
    )

    static let nocturne = MeshSpec(
        base: Color(hex: 0x10141C),
        swatch: Color(hex: 0x4850A0),
        glows: [
            .init(x: 0.25, y: 0.20, radius: 0.65, color: Color(hex: 0x283868)),
            .init(x: 0.70, y: 0.32, radius: 0.72, color: Color(hex: 0x4850A0)),
            .init(x: 0.42, y: 0.58, radius: 0.78, color: Color(hex: 0x3A2858)),
            .init(x: 0.15, y: 0.85, radius: 0.55, color: Color(hex: 0x302848)),
            .init(x: 0.88, y: 0.78, radius: 0.60, color: Color(hex: 0x203050)),
        ]
    )
}

enum ExportAspect: String, CaseIterable, Identifiable {
    case stories = "9:16"
    case portrait = "4:5"
    case square = "1:1"
    case landscape = "3:2"
    case wide = "16:9"

    var id: String { rawValue }

    var width: CGFloat {
        switch self {
        case .stories: return 9
        case .portrait: return 4
        case .square: return 1
        case .landscape: return 3
        case .wide: return 16
        }
    }

    var height: CGFloat {
        switch self {
        case .stories: return 16
        case .portrait: return 5
        case .square: return 1
        case .landscape: return 2
        case .wide: return 9
        }
    }

    var label: String {
        switch self {
        case .stories: return "Story"
        case .portrait: return "Post"
        case .square: return "Square"
        case .landscape: return "Landscape"
        case .wide: return "Wide"
        }
    }

    static let `default`: ExportAspect = .landscape
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}
