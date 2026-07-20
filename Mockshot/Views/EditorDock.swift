import SwiftUI

/// Compact native control panel under the preview.
struct EditorDock: View {
    @ObservedObject var store: MockshotStore

    var body: some View {
        VStack(spacing: 16) {
            aspectRow
            backgroundRow
            actionRow
        }
        .padding(16)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.regularMaterial)
        }
    }

    private var aspectRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Export Size")
                .font(.caption)
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(0.4)

            Picker("Export Size", selection: $store.aspect) {
                ForEach(ExportAspect.allCases) { ratio in
                    Text(ratio.label).tag(ratio)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
        }
    }

    private var backgroundRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Background")
                .font(.caption)
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(0.4)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(BackgroundPreset.all) { preset in
                        Button {
                            store.background = preset
                        } label: {
                            Circle()
                                .fill(preset.color)
                                .frame(width: 32, height: 32)
                                .overlay {
                                    Circle()
                                        .strokeBorder(Color.primary.opacity(0.15), lineWidth: 1)
                                }
                                .overlay {
                                    if store.background.id == preset.id {
                                        Circle()
                                            .strokeBorder(Color.accentColor, lineWidth: 2.5)
                                            .padding(-3)
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(preset.id)
                        .accessibilityAddTraits(store.background.id == preset.id ? .isSelected : [])
                    }
                }
                .padding(.vertical, 4)
                .padding(.horizontal, 2)
            }
        }
    }

    private var actionRow: some View {
        HStack(spacing: 12) {
            if store.hasScreenshot {
                PhotoImportButton { images in
                    if let image = images.first {
                        store.setScreenshot(image)
                    }
                } label: {
                    Label("Replace", systemImage: "photo")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)

                Button {
                    store.export()
                } label: {
                    if store.isExporting {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    } else {
                        Label("Export", systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(store.isExporting)
            } else {
                PhotoImportButton { images in
                    if let image = images.first {
                        store.setScreenshot(image)
                    }
                } label: {
                    Label("Choose Screenshot", systemImage: "plus")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
        }
    }
}
