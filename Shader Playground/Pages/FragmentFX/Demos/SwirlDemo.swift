import SwiftUI

struct SwirlDemo: Demo {
    let id = "swirl"
    let title = "Swirl"
    let summary = "Radial swirl warp"
    let category: DemoCategory = .fragmentFX
    let state = SwirlState()

    func makeContentView() -> AnyView {
        AnyView(
            MetalView { ctx, view in
                let r = SwirlRenderer(context: ctx, view: view)
                r.strength = state.strength
                r.radius = state.radius
                return r
            }
            .id("swirl-\(state.strength)-\(state.radius)")
            .ignoresSafeArea()
        )
    }

    func makeDebugPanel() -> AnyView? {
        AnyView(
            VStack(alignment: .leading, spacing: 12) {
                Text("Swirl Controls").font(.headline)
                HStack { Text("Strength"); Slider(value: Binding(get: { Double(state.strength) }, set: { state.strength = Float($0) }), in: 0...5) }
                HStack { Text("Radius"); Slider(value: Binding(get: { Double(state.radius) }, set: { state.radius = Float($0) }), in: 0.1...0.8) }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(.ultraThinMaterial)
        )
    }

    var exportItems: [ExportItem] {
        [
            ExportItem(id: "swirl-swift", fileName: "SwirlRenderer.swift", contents: swirlRendererSource),
            ExportItem(id: "fragmentfx-metal", fileName: "FragmentFX.metal", contents: fragmentFXMetalSource),
        ]
    }
}

private let swirlRendererSource = """
// SwirlRenderer.swift exported snippet
// (trimmed: identical to project version)
"""

private let fragmentFXMetalSource = """
// FragmentFX.metal exported snippet
// (trimmed: identical to project version)
"""


