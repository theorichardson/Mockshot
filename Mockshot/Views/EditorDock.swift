import SwiftUI

/// Bottom toolbar: system liquid-glass circular icon controls and export capsule.
struct EditorDock: View {
    @ObservedObject var store: MockshotStore

    /// Shared label box so every circle control keeps the same chrome size
    /// (SF Symbols like `plus` vs `photo` have different intrinsic widths).
    private let glyphSide: CGFloat = 22

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            HStack(spacing: 8) {
                photoButton
                aspectMenu
                backgroundMenu
                shadowMenu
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
            Picker("Export Size", selection: aspectSelection) {
                Section {
                    ForEach(ExportAspect.canvasCases) { ratio in
                        Text("\(ratio.label)  \(ratio.rawValue)").tag(ratio)
                    }
                }
                Section("No background") {
                    Text("\(ExportAspect.cutout.label)  \(ExportAspect.cutout.rawValue)")
                        .tag(ExportAspect.cutout)
                }
            }
        } label: {
            Image(systemName: store.aspect.isCutout ? "iphone" : "aspectratio")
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
            Section("Solid") {
                ForEach(BackgroundPreset.solids) { preset in
                    backgroundButton(preset)
                }
            }
            Section("Mesh") {
                ForEach(BackgroundPreset.meshes) { preset in
                    backgroundButton(preset)
                }
            }
        } label: {
            BackgroundSwatch(preset: store.background)
                .frame(width: 18, height: 18)
                .frame(width: glyphSide, height: glyphSide)
                .accessibilityLabel("Background, \(store.background.id)")
        }
        .menuStyle(.button)
        .dockGlassCircleButton()
        .disabled(!store.aspect.usesBackground)
        .opacity(store.aspect.usesBackground ? 1 : 0.4)
        .accessibilityHint(store.aspect.usesBackground ? "" : "Unavailable for cutout export")
    }

    private var shadowMenu: some View {
        Menu {
            ForEach(ShadowPreset.all) { preset in
                shadowButton(preset)
            }
        } label: {
            Image(systemName: "lightspectrum.horizontal")
                .imageScale(.large)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Color.primary)
                .frame(width: glyphSide, height: glyphSide)
                .accessibilityLabel("Shadow, \(store.shadow.id)")
        }
        .menuStyle(.button)
        .dockGlassCircleButton()
    }

    private var aspectSelection: Binding<ExportAspect> {
        Binding(
            get: { store.aspect },
            set: { store.selectAspect($0) }
        )
    }

    private func backgroundButton(_ preset: BackgroundPreset) -> some View {
        Button {
            store.selectBackground(preset)
        } label: {
            Label {
                HStack {
                    Text(preset.id)
                    if store.background.id == preset.id {
                        Image(systemName: "checkmark")
                    }
                }
            } icon: {
                BackgroundSwatch(preset: preset)
                    .frame(width: 16, height: 16)
            }
        }
    }

    private func shadowButton(_ preset: ShadowPreset) -> some View {
        Button {
            store.selectShadow(preset)
        } label: {
            Label {
                HStack {
                    Text(preset.id)
                    if store.shadow.id == preset.id {
                        Image(systemName: "checkmark")
                    }
                }
            } icon: {
                ShadowSwatch(preset: preset)
                    .frame(width: 16, height: 16)
            }
        }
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
