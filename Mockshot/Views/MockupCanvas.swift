import SwiftUI

/// Live preview of the export canvas (background + framed screenshot).
struct MockupCanvas: View {
    @ObservedObject var store: MockshotStore

    var body: some View {
        GeometryReader { geo in
            let canvas = fittedCanvas(in: geo.size, aspect: store.aspect)

            ZStack {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(store.background.color)
                    .frame(width: canvas.width, height: canvas.height)
                    .overlay {
                        phoneContent(in: canvas)
                            .padding(canvasPadding(for: canvas))
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .shadow(color: .black.opacity(0.12), radius: 24, y: 12)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .animation(.easeInOut(duration: 0.22), value: store.aspect)
            .animation(.easeInOut(duration: 0.2), value: store.background.id)
        }
    }

    @ViewBuilder
    private func phoneContent(in canvas: CGSize) -> some View {
        let phone = PhoneFrameView(
            screenshot: store.screenshot,
            showsEmptyPrompt: !store.hasScreenshot
        )
        .frame(maxWidth: canvas.width * 0.72, maxHeight: canvas.height * 0.92)

        if store.hasScreenshot {
            PhotoImportButton { images in
                if let image = images.first {
                    store.setScreenshot(image)
                }
            } label: {
                phone
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Replace screenshot")
        } else {
            PhotoImportButton { images in
                if let image = images.first {
                    store.setScreenshot(image)
                }
            } label: {
                phone
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Add screenshot")
        }
    }

    private func fittedCanvas(in size: CGSize, aspect: ExportAspect) -> CGSize {
        let availW = max(8, size.width - 4)
        let availH = max(8, size.height - 4)
        let width = min(availW, availH * (aspect.width / aspect.height))
        let height = width * (aspect.height / aspect.width)
        return CGSize(width: floor(width), height: floor(height))
    }

    private func canvasPadding(for canvas: CGSize) -> CGFloat {
        max(10, min(28, min(canvas.width, canvas.height) * 0.045))
    }
}
