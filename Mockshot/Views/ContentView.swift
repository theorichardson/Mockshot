import SwiftUI

struct ContentView: View {
    @ObservedObject var store: MockshotStore

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    MockupCanvas(store: store)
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
                if let message = store.toastMessage {
                    Text(message)
                        .font(.subheadline.weight(.medium))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(.regularMaterial, in: Capsule())
                        .padding(.bottom, 72)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .allowsHitTesting(false)
                }
            }
            .animation(.easeOut(duration: 0.2), value: store.toastMessage)
        }
        .sheet(item: $store.shareItem) { payload in
            ShareSheet(items: [payload.fileURL])
                .presentationDetents([.medium, .large])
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
