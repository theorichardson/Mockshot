import SwiftUI

struct BackgroundPreset: Identifiable, Hashable {
    let id: String
    let color: Color

    var uiColor: UIColor { UIColor(color) }

    static let all: [BackgroundPreset] = [
        .init(id: "Soft Gray", color: Color(hex: 0xE8E9EB)),
        .init(id: "White", color: Color(hex: 0xFFFFFF)),
        .init(id: "Black", color: Color(hex: 0x0A0A0A)),
        .init(id: "Slate", color: Color(hex: 0x2C3340)),
        .init(id: "Blue", color: Color(hex: 0xA8C5E2)),
        .init(id: "Green", color: Color(hex: 0xC5D5C8)),
        .init(id: "Sand", color: Color(hex: 0xE4D5C3)),
        .init(id: "Rose", color: Color(hex: 0xE4CDD0)),
    ]

    static let `default` = all[0]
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
