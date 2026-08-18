import SwiftUI

/// Live preview of the export canvas (background or cutout checkerboard + framed screenshot).
/// Takes value props (not the whole store) so menu selection can update without
/// rebuilding this heavy tree until deferred canvas state catches up.
struct MockupCanvas: View {
    let screenshot: UIImage?
    let background: BackgroundPreset
    let aspect: ExportAspect
    let shadow: ShadowPreset
    let onPickScreenshot: ([UIImage]) -> Void

    var body: some View {
        GeometryReader { geo in
            let canvas = fittedCanvas(in: geo.size, aspect: aspect)

            ZStack {
                // Background is a sibling so swapping it doesn't rebuild the phone tree.
                Group {
                    if aspect.isCutout {
                        TransparencyCheckerboard()
                    } else {
                        BackgroundFillView(preset: background)
                    }
                }
                .frame(width: canvas.width, height: canvas.height)

                phoneContent(in: canvas)
                    .padding(canvasPadding(for: canvas))
                    .frame(width: canvas.width, height: canvas.height)
            }
            .frame(width: canvas.width, height: canvas.height)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(color: .black.opacity(0.12), radius: 24, y: 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .animation(.easeInOut(duration: 0.22), value: aspect)
        }
    }

    @ViewBuilder
    private func phoneContent(in canvas: CGSize) -> some View {
        let hasScreenshot = screenshot != nil
        let phone = PhoneFrameView(
            screenshot: screenshot,
            showsEmptyPrompt: !hasScreenshot,
            shadow: shadow
        )
        .frame(
            maxWidth: canvas.width * phoneWidthFill,
            maxHeight: canvas.height * phoneHeightFill
        )

        PhotoImportButton(onImages: onPickScreenshot) {
            phone
        }
        .buttonStyle(.plain)
        .accessibilityLabel(hasScreenshot ? "Replace screenshot" : "Add screenshot")
    }

    private func fittedCanvas(in size: CGSize, aspect: ExportAspect) -> CGSize {
        let availW = max(8, size.width - 4)
        let availH = max(8, size.height - 4)
        let width = min(availW, availH * (aspect.width / aspect.height))
        let height = width * (aspect.height / aspect.width)
        return CGSize(width: floor(width), height: floor(height))
    }

    private func canvasPadding(for canvas: CGSize) -> CGFloat {
        let base = max(10, min(28, min(canvas.width, canvas.height) * 0.045))
        if aspect.isCutout, shadow.isEnabled {
            return max(base, min(canvas.width, canvas.height) * 0.08)
        }
        return base
    }

    private var phoneWidthFill: CGFloat {
        if aspect.isCutout {
            return shadow.isEnabled ? 0.78 : 0.90
        }
        return 0.72
    }

    private var phoneHeightFill: CGFloat {
        if aspect.isCutout, shadow.isEnabled {
            return 0.84
        }
        return 0.92
    }
}
