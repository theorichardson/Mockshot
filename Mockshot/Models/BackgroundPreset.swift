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

    /// Warm, muted sunrise — sand and dusty terracotta instead of candy pastels.
    static let dawnMist = MeshSpec(
        base: Color(hex: 0xF2E9DC),
        swatch: Color(hex: 0xD9A788),
        glows: [
            .init(x: 0.12, y: 0.18, radius: 0.72, color: Color(hex: 0xE3C9A6)),
            .init(x: 0.78, y: 0.22, radius: 0.68, color: Color(hex: 0xC98F72)),
            .init(x: 0.48, y: 0.55, radius: 0.80, color: Color(hex: 0xD9A788)),
            .init(x: 0.22, y: 0.82, radius: 0.60, color: Color(hex: 0xB9C2A4)),
            .init(x: 0.88, y: 0.78, radius: 0.55, color: Color(hex: 0xC9B49A)),
        ]
    )

    /// Warm neutral stone — soft clay and greige, editorial rather than pastel.
    static let porcelain = MeshSpec(
        base: Color(hex: 0xF4EFE7),
        swatch: Color(hex: 0xC9AD97),
        glows: [
            .init(x: 0.20, y: 0.25, radius: 0.70, color: Color(hex: 0xE1D2BC)),
            .init(x: 0.82, y: 0.30, radius: 0.65, color: Color(hex: 0xC2A98F)),
            .init(x: 0.55, y: 0.48, radius: 0.75, color: Color(hex: 0xD8CFC0)),
            .init(x: 0.30, y: 0.85, radius: 0.58, color: Color(hex: 0xB9A290)),
            .init(x: 0.75, y: 0.80, radius: 0.62, color: Color(hex: 0xCBC0AC)),
        ]
    )

    /// Cool sophisticated stone gray — quiet, no blue or lilac cast.
    static let silverHaze = MeshSpec(
        base: Color(hex: 0xD6D2C9),
        swatch: Color(hex: 0x9C9689),
        glows: [
            .init(x: 0.18, y: 0.20, radius: 0.68, color: Color(hex: 0xE5E1D6)),
            .init(x: 0.75, y: 0.28, radius: 0.72, color: Color(hex: 0x8B8579)),
            .init(x: 0.42, y: 0.58, radius: 0.78, color: Color(hex: 0xC7C2B4)),
            .init(x: 0.15, y: 0.82, radius: 0.55, color: Color(hex: 0xA39C8C)),
            .init(x: 0.88, y: 0.75, radius: 0.60, color: Color(hex: 0xB8AF9E)),
        ]
    )

    /// Muted dusty sunset — burnt clay, ochre and denim, not neon coral.
    static let horizon = MeshSpec(
        base: Color(hex: 0xD9BFA9),
        swatch: Color(hex: 0xB9754F),
        glows: [
            .init(x: 0.15, y: 0.15, radius: 0.70, color: Color(hex: 0xC98F60)),
            .init(x: 0.55, y: 0.28, radius: 0.75, color: Color(hex: 0xB9754F)),
            .init(x: 0.88, y: 0.35, radius: 0.62, color: Color(hex: 0x8A6E5C)),
            .init(x: 0.28, y: 0.72, radius: 0.68, color: Color(hex: 0x9C7C6E)),
            .init(x: 0.78, y: 0.85, radius: 0.72, color: Color(hex: 0x6E7E82)),
        ]
    )

    /// Deep warm dusk — burnt umber and wine, moody rather than sci-fi purple.
    static let emberDusk = MeshSpec(
        base: Color(hex: 0x1C130E),
        swatch: Color(hex: 0x6B3A2C),
        glows: [
            .init(x: 0.22, y: 0.25, radius: 0.70, color: Color(hex: 0x5F3226)),
            .init(x: 0.72, y: 0.20, radius: 0.58, color: Color(hex: 0x4A2A28)),
            .init(x: 0.45, y: 0.52, radius: 0.78, color: Color(hex: 0x38201C)),
            .init(x: 0.18, y: 0.80, radius: 0.60, color: Color(hex: 0x4A2E24)),
            .init(x: 0.85, y: 0.70, radius: 0.65, color: Color(hex: 0x2E2420)),
        ]
    )

    /// Deep quiet dark with a whisper of plum and slate — no neon violet.
    static let voidGlow = MeshSpec(
        base: Color(hex: 0x0F0E10),
        swatch: Color(hex: 0x463A44),
        glows: [
            .init(x: 0.28, y: 0.30, radius: 0.72, color: Color(hex: 0x362C36)),
            .init(x: 0.75, y: 0.25, radius: 0.60, color: Color(hex: 0x2A2830)),
            .init(x: 0.52, y: 0.55, radius: 0.82, color: Color(hex: 0x463A44)),
            .init(x: 0.20, y: 0.78, radius: 0.55, color: Color(hex: 0x30262A)),
            .init(x: 0.85, y: 0.80, radius: 0.62, color: Color(hex: 0x1E2228)),
        ]
    )

    /// Deep forest and moss — nature-toned dark, not teal/violet tech-gradient.
    static let aurora = MeshSpec(
        base: Color(hex: 0x11180F),
        swatch: Color(hex: 0x3E5240),
        glows: [
            .init(x: 0.20, y: 0.22, radius: 0.68, color: Color(hex: 0x33452E)),
            .init(x: 0.78, y: 0.28, radius: 0.70, color: Color(hex: 0x24342A)),
            .init(x: 0.48, y: 0.50, radius: 0.80, color: Color(hex: 0x3E5240)),
            .init(x: 0.25, y: 0.82, radius: 0.58, color: Color(hex: 0x2C3A24)),
            .init(x: 0.82, y: 0.75, radius: 0.64, color: Color(hex: 0x1E2C28)),
        ]
    )

    /// Deep charcoal night with warm slate — grounded, not saturated indigo.
    static let nocturne = MeshSpec(
        base: Color(hex: 0x15141A),
        swatch: Color(hex: 0x4A4048),
        glows: [
            .init(x: 0.25, y: 0.20, radius: 0.65, color: Color(hex: 0x2E2A30)),
            .init(x: 0.70, y: 0.32, radius: 0.72, color: Color(hex: 0x4A4048)),
            .init(x: 0.42, y: 0.58, radius: 0.78, color: Color(hex: 0x342E30)),
            .init(x: 0.15, y: 0.85, radius: 0.55, color: Color(hex: 0x282430)),
            .init(x: 0.88, y: 0.78, radius: 0.60, color: Color(hex: 0x201E24)),
        ]
    )
}

enum ExportAspect: String, CaseIterable, Identifiable {
    case stories = "9:16"
    case portrait = "4:5"
    case square = "1:1"
    case landscape = "3:2"
    case wide = "16:9"
    /// Transparent PNG cropped to the phone (and its shadow).
    case cutout = "PNG"

    var id: String { rawValue }

    var width: CGFloat {
        switch self {
        case .stories: return 9
        case .portrait: return 4
        case .square: return 1
        case .landscape: return 3
        case .wide: return 16
        case .cutout: return 1
        }
    }

    var height: CGFloat {
        switch self {
        case .stories: return 16
        case .portrait: return 5
        case .square: return 1
        case .landscape: return 2
        case .wide: return 9
        case .cutout: return PhoneFrameMetrics.aspectRatio
        }
    }

    var label: String {
        switch self {
        case .stories: return "Story"
        case .portrait: return "Post"
        case .square: return "Square"
        case .landscape: return "Landscape"
        case .wide: return "Wide"
        case .cutout: return "Cutout"
        }
    }

    var isCutout: Bool { self == .cutout }

    var usesBackground: Bool { !isCutout }

    static var canvasCases: [ExportAspect] {
        allCases.filter { !$0.isCutout }
    }

    var exportFilenameToken: String {
        switch self {
        case .cutout:
            return "cutout"
        default:
            return rawValue.replacingOccurrences(of: ":", with: "x")
        }
    }

    static let `default`: ExportAspect = .square
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}
