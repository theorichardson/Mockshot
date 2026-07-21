import SwiftUI

@main
struct MockshotApp: App {
    @StateObject private var store = MockshotStore()
    @Environment(\.scenePhase) private var scenePhase

    init() {
        // Kick off mesh rasterization before the first background menu tap.
        BackgroundPreviewCache.shared.prewarmIfNeeded()
    }

    var body: some Scene {
        WindowGroup {
            ContentView(store: store)
                .onOpenURL { url in
                    handleIncomingURL(url)
                }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                store.importSharedScreenshotIfNeeded()
            }
        }
    }

    private func handleIncomingURL(_ url: URL) {
        guard url.scheme == SharedInbox.urlScheme else { return }
        store.importSharedScreenshotIfNeeded()
    }
}
