import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

@MainActor
final class MockshotStore: ObservableObject {
    @Published var screenshot: UIImage?
    /// Menu / dock selection — updates immediately so picks feel snappy.
    @Published var background: BackgroundPreset = .default
    @Published var aspect: ExportAspect = .default
    @Published var shadow: ShadowPreset = .default
    /// Canvas render state — applied after the menu can dismiss.
    @Published private(set) var canvasBackground: BackgroundPreset = .default
    @Published private(set) var canvasAspect: ExportAspect = .default
    @Published private(set) var canvasShadow: ShadowPreset = .default
    @Published var isExporting = false
    @Published var toastMessage: String?
    @Published var shareItem: SharePayload?

    private var toastTask: Task<Void, Never>?
    private var canvasSyncTask: Task<Void, Never>?

    var hasScreenshot: Bool { screenshot != nil }

    /// Updates selection and canvas together. Preview meshes are pre-rendered bitmaps,
    /// so applying immediately stays snappy even on the first pick.
    func selectBackground(_ preset: BackgroundPreset) {
        background = preset
        applyCanvasBackground(preset)
    }

    func selectAspect(_ ratio: ExportAspect) {
        aspect = ratio
        scheduleCanvasSync()
    }

    func selectShadow(_ preset: ShadowPreset) {
        shadow = preset
        applyCanvasShadow(preset)
    }

    func setScreenshot(_ image: UIImage?) {
        withTransaction(Transaction(animation: .easeOut(duration: 0.18))) {
            screenshot = image
        }
        if image != nil {
            showToast("Screenshot added")
        }
    }

    private func applyCanvasBackground(_ preset: BackgroundPreset) {
        canvasSyncTask?.cancel()
        // Yield one turn so the menu checkmark / dismiss can paint first.
        canvasSyncTask = Task { @MainActor in
            await Task.yield()
            guard !Task.isCancelled else { return }
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) {
                if canvasBackground.id != preset.id {
                    canvasBackground = preset
                }
            }
        }
    }

    private func applyCanvasShadow(_ preset: ShadowPreset) {
        canvasSyncTask?.cancel()
        canvasSyncTask = Task { @MainActor in
            await Task.yield()
            guard !Task.isCancelled else { return }
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) {
                if canvasShadow.id != preset.id {
                    canvasShadow = preset
                }
            }
        }
    }

    private func scheduleCanvasSync() {
        canvasSyncTask?.cancel()
        let nextBackground = background
        let nextAspect = aspect
        let nextShadow = shadow
        canvasSyncTask = Task { @MainActor in
            await Task.yield()
            guard !Task.isCancelled else { return }
            if canvasBackground.id != nextBackground.id {
                canvasBackground = nextBackground
            }
            if canvasAspect != nextAspect {
                canvasAspect = nextAspect
            }
            if canvasShadow.id != nextShadow.id {
                canvasShadow = nextShadow
            }
        }
    }

    /// Pulls a screenshot written by the Share extension (Photos → Mockshot).
    func importSharedScreenshotIfNeeded() {
        guard SharedInbox.hasPendingImage() else { return }
        guard let image = SharedInbox.consumePendingImage() else {
            showToast("Couldn't import shared image")
            return
        }
        setScreenshot(image)
    }

    func clear() {
        screenshot = nil
        showToast("Cleared")
    }

    func export() {
        guard let screenshot, !isExporting else { return }
        isExporting = true
        showToast("Exporting...")

        let shot = screenshot
        let bg = background
        let ratio = aspect
        let dropShadow = shadow

        Task.detached(priority: .userInitiated) {
            do {
                let image = try MockshotExporter.export(
                    screenshot: shot,
                    background: bg,
                    aspect: ratio,
                    shadow: dropShadow
                )
                let data = try MockshotExporter.pngData(from: image)
                let name = "mockup-\(ratio.rawValue.replacingOccurrences(of: ":", with: "x"))-\(Int(image.size.width))x\(Int(image.size.height)).png"
                await MainActor.run {
                    self.isExporting = false
                    self.clearToast()
                    self.shareItem = SharePayload(filename: name, data: data, preview: image)
                }
            } catch {
                await MainActor.run {
                    self.isExporting = false
                    self.showToast("Export failed")
                }
            }
        }
    }

    func showToast(_ message: String) {
        toastTask?.cancel()
        toastMessage = message
        toastTask = Task {
            try? await Task.sleep(nanoseconds: 1_600_000_000)
            guard !Task.isCancelled else { return }
            toastMessage = nil
        }
    }

    func clearToast() {
        toastTask?.cancel()
        toastTask = nil
        toastMessage = nil
    }
}

struct SharePayload: Identifiable {
    let id = UUID()
    let filename: String
    let data: Data
    let preview: UIImage

    var fileURL: URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        try? data.write(to: url, options: .atomic)
        return url
    }
}
