import SwiftUI

/// Bottom toolbar: system liquid-glass circular icon controls and export capsule.
struct EditorDock: View {
    @ObservedObject var store: MockshotStore

    /// Shared label box so every circle control keeps the same chrome size
    /// (SF Symbols like `plus` vs `photo` have different intrinsic widths).
    private let glyphSide: CGFloat = 22

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            HStack(spacing: 0) {
                photoButton
                aspectMenu
                backgroundMenu
            }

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
            // Stack both glyphs so swapping icons never changes layout width.
            ZStack {
                Image(systemName: "plus")
                    .opacity(store.hasScreenshot ? 0 : 1)
                Image(systemName: "photo")
                    .opacity(store.hasScreenshot ? 1 : 0)
            }
            .imageScale(.large)
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(Color.primary)
            .frame(width: glyphSide, height: glyphSide)
            .accessibilityLabel(store.hasScreenshot ? "Replace screenshot" : "Add screenshot")
        }
        .dockGlassCircleButton()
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
                .frame(width: glyphSide, height: glyphSide)
                .accessibilityLabel("Export size, \(store.aspect.label)")
        }
        .menuStyle(.button)
        .dockGlassCircleButton()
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
                .frame(width: glyphSide, height: glyphSide)
                .accessibilityLabel("Background, \(store.background.id)")
        }
        .menuStyle(.button)
        .dockGlassCircleButton()
    }

    private var exportButton: some View {
        Button {
            store.export()
        } label: {
            Label("Export", systemImage: "square.and.arrow.up")
                .fontWeight(.semibold)
        }
        .dockGlassCapsuleButton()
        .disabled(!store.hasScreenshot || store.isExporting)
    }
}

private extension View {
    /// System circular glass button — matches toolbar chrome and Menu morph transitions.
    @ViewBuilder
    func dockGlassCircleButton() -> some View {
        if #available(iOS 26.0, *) {
            self
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
                .controlSize(.large)
        } else {
            self
                .buttonStyle(.plain)
                .frame(width: 52, height: 52)
                .background(.thinMaterial, in: Circle())
        }
    }

    /// System capsule glass button for text+icon actions.
    @ViewBuilder
    func dockGlassCapsuleButton() -> some View {
        if #available(iOS 26.0, *) {
            self
                .buttonStyle(.glass)
                .controlSize(.large)
        } else {
            self
                .buttonStyle(.plain)
                .padding(.horizontal, 14)
                .frame(height: 52)
                .background(.thinMaterial, in: Capsule())
        }
    }
}
