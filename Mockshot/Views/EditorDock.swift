import SwiftUI

/// Bottom toolbar: circular icon controls sized to match the export button.
struct EditorDock: View {
    @ObservedObject var store: MockshotStore

    @State private var controlDiameter: CGFloat = 56

    private var controlFont: Font { .body.weight(.semibold) }

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            photoButton
            aspectMenu
            backgroundMenu

            Spacer(minLength: 8)

            exportButton
                .overlay {
                    GeometryReader { geo in
                        Color.clear.preference(key: DockControlHeightKey.self, value: geo.size.height)
                    }
                }
        }
        .onPreferenceChange(DockControlHeightKey.self) { height in
            guard height > 1, abs(height - controlDiameter) > 0.5 else { return }
            controlDiameter = height
        }
    }

    private var photoButton: some View {
        PhotoImportButton { images in
            if let image = images.first {
                store.setScreenshot(image)
            }
        } label: {
            circularControl {
                Image(systemName: store.hasScreenshot ? "photo" : "plus")
            }
            .accessibilityLabel(store.hasScreenshot ? "Replace screenshot" : "Add screenshot")
        }
        .buttonStyle(.plain)
    }

    private var aspectMenu: some View {
        Menu {
            Picker("Export Size", selection: $store.aspect) {
                ForEach(ExportAspect.allCases) { ratio in
                    Text("\(ratio.label)  \(ratio.rawValue)").tag(ratio)
                }
            }
        } label: {
            circularControl {
                Image(systemName: "aspectratio")
            }
            .accessibilityLabel("Export size, \(store.aspect.label)")
        }
        .buttonStyle(.plain)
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
            circularControl {
                Circle()
                    .fill(store.background.color)
                    .frame(width: 18, height: 18)
                    .overlay {
                        Circle()
                            .strokeBorder(Color.primary.opacity(0.25), lineWidth: 1)
                    }
            }
            .accessibilityLabel("Background, \(store.background.id)")
        }
        .buttonStyle(.plain)
    }

    private var exportButton: some View {
        Button {
            store.export()
        } label: {
            if store.isExporting {
                ProgressView()
                    .frame(minWidth: 88)
            } else {
                Label("Export", systemImage: "square.and.arrow.up")
                    .font(controlFont)
            }
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .buttonBorderShape(.capsule)
        .disabled(!store.hasScreenshot || store.isExporting)
    }

    private func circularControl<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .font(controlFont)
            .imageScale(.medium)
            .foregroundStyle(.primary)
            .frame(width: controlDiameter, height: controlDiameter)
            .background {
                Circle()
                    .fill(Color(.secondarySystemFill))
            }
            .contentShape(Circle())
    }
}

private struct DockControlHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}
