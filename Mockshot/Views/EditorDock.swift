import SwiftUI

/// Bottom toolbar: liquid-glass circular icon controls and export capsule.
struct EditorDock: View {
    @ObservedObject var store: MockshotStore

    private let controlSide: CGFloat = 52

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            photoButton
            aspectMenu
            backgroundMenu

            Spacer(minLength: 8)

            exportButton
        }
    }

    private var photoButton: some View {
        PhotoImportButton { images in
            if let image = images.first {
                store.setScreenshot(image)
            }
        } label: {
            Image(systemName: store.hasScreenshot ? "photo" : "plus")
                .imageScale(.large)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Color.primary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Circle())
                .accessibilityLabel(store.hasScreenshot ? "Replace screenshot" : "Add screenshot")
        }
        .buttonStyle(.plain)
        .frame(width: controlSide, height: controlSide)
        .contentShape(Circle())
        .dockGlassCircle()
    }

    private var aspectMenu: some View {
        Menu {
            Picker("Export Size", selection: $store.aspect) {
                ForEach(ExportAspect.allCases) { ratio in
                    Text("\(ratio.label)  \(ratio.rawValue)").tag(ratio)
                }
            }
        } label: {
            Image(systemName: "aspectratio")
                .imageScale(.large)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Color.primary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Circle())
                .accessibilityLabel("Export size, \(store.aspect.label)")
        }
        .buttonStyle(.plain)
        .frame(width: controlSide, height: controlSide)
        .contentShape(Circle())
        // Menu + regular glass flashes opaque on dismiss; keep chrome on a sibling layer.
        .dockGlassMenuCircle()
    }

    private var backgroundMenu: some View {
        Menu {
            Picker("Background", selection: $store.background) {
                ForEach(BackgroundPreset.all) { preset in
                    Label {
                        Text(preset.id)
                    } icon: {
                        Image(systemName: "circle.fill")
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(preset.color)
                    }
                    .tag(preset)
                }
            }
        } label: {
            Circle()
                .fill(store.background.color)
                .frame(width: 18, height: 18)
                .overlay {
                    Circle()
                        .strokeBorder(Color.primary.opacity(0.25), lineWidth: 1)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Circle())
                .accessibilityLabel("Background, \(store.background.id)")
        }
        .buttonStyle(.plain)
        .frame(width: controlSide, height: controlSide)
        .contentShape(Circle())
        .dockGlassMenuCircle()
    }

    private var exportButton: some View {
        Button {
            store.export()
        } label: {
            Group {
                if store.isExporting {
                    ProgressView()
                } else {
                    HStack(spacing: 6) {
                        Image(systemName: "square.and.arrow.up")
                            .imageScale(.large)
                            .font(.system(size: 17, weight: .medium))
                        Text("Export")
                            .font(.system(size: 18, weight: .medium))
                    }
                }
            }
            .frame(minWidth: 88)
            .frame(maxHeight: .infinity)
            .padding(.horizontal, 14)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .frame(height: controlSide)
        .contentShape(Capsule())
        .dockGlassCapsule()
        .disabled(!store.hasScreenshot || store.isExporting)
    }
}

private extension View {
    /// Regular interactive glass for momentary buttons (photo / export).
    @ViewBuilder
    func dockGlassCircle() -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(.regular.interactive(), in: Circle())
        } else {
            self.background(.thinMaterial, in: Circle())
        }
    }

    @ViewBuilder
    func dockGlassCapsule() -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(.regular.interactive(), in: Capsule())
        } else {
            self.background(.thinMaterial, in: Capsule())
        }
    }

    /// Glass for `Menu` controls: stable regular chrome behind a clear interactive
    /// layer so dismiss doesn't flash an empty/opaque fill (iOS 26 Liquid Glass bug).
    @ViewBuilder
    func dockGlassMenuCircle() -> some View {
        if #available(iOS 26.0, *) {
            self
                .glassEffect(.clear.interactive(), in: Circle())
                .background {
                    Color.clear
                        .glassEffect(.regular, in: Circle())
                }
        } else {
            self.background(.thinMaterial, in: Circle())
        }
    }
}
