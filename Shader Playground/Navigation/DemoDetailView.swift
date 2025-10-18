import SwiftUI

struct DemoDetailView: View {
    var demoId: String?
    @State private var showDebug = true
    @State private var showShare = false

    var body: some View {
        Group {
            if let demoId = demoId, let demo = DemoRegistry.instance(for: demoId) {
                VStack(spacing: 0) {
                    demo.makeContentView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    if showDebug { demo.makeDebugPanel() }
                }
                .toolbar {
                    ToolbarItemGroup(placement: .topBarTrailing) {
                        Button("Debug") { showDebug.toggle() }
                        if let demo = DemoRegistry.instance(for: demoId), !demo.exportItems.isEmpty {
                            Button("Export") { showShare = true }
                        }
                    }
                }
                .sheet(isPresented: $showShare) {
                    if let demo = DemoRegistry.instance(for: demoId), !demo.exportItems.isEmpty,
                       let urls = try? ExportManager.writeFiles(for: demo) {
                        ShareSheet(activityItems: urls)
                    } else {
                        Text("Nothing to export")
                            .padding()
                    }
                }
            } else {
                ContentUnavailableView("Select a Demo", systemImage: "square.grid.2x2")
            }
        }
    }
}


private struct DebugPanelPlaceholder: View {
    var controls: [PlaceholderControl]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(controls) { control in
                switch control.kind {
                case .slider(let label, let value):
                    HStack { Text(label); Spacer(); Text(String(format: "%.2f", value)) }
                case .toggle(let label, let isOn):
                    HStack { Text(label); Spacer(); Text(isOn ? "On" : "Off") }
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
    }
}


