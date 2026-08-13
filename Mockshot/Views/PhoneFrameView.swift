import SwiftUI

struct PhoneFrameView: View {
    let screenshot: UIImage?
    var showsEmptyPrompt: Bool = false
    var shadow: ShadowPreset = .none

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let screen = PhoneFrameMetrics.screenRect(in: size)
            let radius = PhoneFrameMetrics.screenCornerRadius(for: screen.width)

            ZStack {
                Group {
                    if let screenshot {
                        Image(uiImage: screenshot)
                            .resizable()
                            .scaledToFill()
                            .frame(width: screen.width, height: screen.height, alignment: .top)
                            .clipped()
                    } else if showsEmptyPrompt {
                        Image(systemName: "plus")
                            .font(.system(size: 28, weight: .medium))
                            .foregroundStyle(.white.opacity(0.7))
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        Color.black
                    }
                }
                .frame(width: screen.width, height: screen.height)
                .background(Color.black)
                .clipShape(RoundedRectangle(cornerRadius: radius, style: .circular))
                .position(x: screen.midX, y: screen.midY)

                Image("PhoneFrame")
                    .resizable()
                    .interpolation(.high)
                    .frame(width: size.width, height: size.height)
                    .allowsHitTesting(false)
            }
            .modifier(PhoneDropShadowModifier(shadow: shadow, phoneWidth: size.width))
        }
        .aspectRatio(1 / PhoneFrameMetrics.aspectRatio, contentMode: .fit)
    }
}

private struct PhoneDropShadowModifier: ViewModifier {
    let shadow: ShadowPreset
    let phoneWidth: CGFloat

    @ViewBuilder
    func body(content: Content) -> some View {
        if case .drop(let layers) = shadow.style {
            content.phoneDropShadow(layers, phoneWidth: phoneWidth)
        } else {
            content
        }
    }
}
