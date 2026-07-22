import SwiftUI

struct ContentView: View {
    @ObservedObject var store: MockshotStore

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    MockupCanvas(
                        screenshot: store.screenshot,
                        background: store.canvasBackground,
                        aspect: store.canvasAspect,
                        shadow: store.canvasShadow,
                        onPickScreenshot: { images in
                            if let image = images.first {
                                store.setScreenshot(image)
                            }
                        }
                    )
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                    EditorDock(store: store)
                        .padding(.horizontal, 24)
                        .padding(.top, 12)
                        .padding(.bottom, 10)
                }
            }
            .navigationTitle("Mockup")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if store.hasScreenshot {
                        Button("Clear", role: .destructive) {
                            store.clear()
                        }
                        .disabled(store.isExporting)
                    }
                }
            }
            .overlay(alignment: .bottom) {
                Text(store.toastMessage ?? " ")
                    .font(.subheadline.weight(.medium))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(.regularMaterial, in: Capsule())
                    .padding(.bottom, 72)
                    .opacity(store.toastMessage == nil ? 0 : 1)
                    .allowsHitTesting(false)
                    .accessibilityHidden(store.toastMessage == nil)
            }
            .animation(.easeOut(duration: 0.2), value: store.toastMessage == nil)
        }
        .sheet(item: $store.shareItem) { payload in
            ShareSheet(items: [payload.fileURL])
                .presentationDetents([.medium, .large])
        }
        .task {
            BackgroundPreviewCache.shared.prewarmIfNeeded()
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    ContentView(store: MockshotStore())
}
