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
                groundShadow(phoneSize: size)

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

    @ViewBuilder
    private func groundShadow(phoneSize: CGSize) -> some View {
        if case .ground(let layers) = shadow.style {
            ZStack {
                ForEach(Array(layers.enumerated()), id: \.offset) { _, layer in
                    groundLayer(layer, phoneSize: phoneSize)
                }
            }
            .allowsHitTesting(false)
        }
    }

    /// A single soft-edged ellipse with a radial falloff, rather than a flat
    /// tint, so each pass reads as a real pool of light occlusion.
    private func groundLayer(_ ground: ShadowPreset.Ground, phoneSize: CGSize) -> some View {
        let w = phoneSize.width * ground.width
        let h = phoneSize.width * ground.height
        return Ellipse()
            .fill(
                RadialGradient(
                    colors: [
                        .black.opacity(ground.opacity),
                        .black.opacity(ground.opacity * 0.45),
                        .black.opacity(0),
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: w / 2
                )
            )
            .frame(width: w, height: h)
            .blur(radius: phoneSize.width * ground.blur)
            .position(
                x: phoneSize.width / 2,
                y: phoneSize.height + phoneSize.width * ground.y
            )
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
