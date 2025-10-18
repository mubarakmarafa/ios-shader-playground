import SwiftUI

struct RippleDemo: Demo {
    let id = "ripple"
    let title = "Ripple"
    let summary = "Touch-driven ripple distortion"
    let category: DemoCategory = .fragmentFX
    let state = RippleState()

    func makeContentView() -> AnyView {
        AnyView(
            MetalView { ctx, view in
                let r = RippleRenderer(context: ctx, view: view)
                r.amplitude = state.amplitude
                r.frequency = state.frequency
                return r
            }
            .id("ripple-\(state.amplitude)-\(state.frequency)")
            .ignoresSafeArea()
        )
    }

    func makeDebugPanel() -> AnyView? {
        AnyView(
            VStack(alignment: .leading, spacing: 12) {
                Text("Ripple Controls").font(.headline)
                HStack { Text("Amplitude"); Slider(value: Binding(get: { Double(state.amplitude) }, set: { state.amplitude = Float($0) }), in: 0...0.6) }
                HStack { Text("Frequency"); Slider(value: Binding(get: { Double(state.frequency) }, set: { state.frequency = Float($0) }), in: 1...24) }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(.ultraThinMaterial)
        )
    }

    var exportItems: [ExportItem] {
        [
            ExportItem(id: "ripple-swift", fileName: "RippleRenderer.swift", contents: rippleRendererSource),
            ExportItem(id: "fragmentfx-metal", fileName: "FragmentFX.metal", contents: fragmentFXMetalSource),
        ]
    }
}

private let rippleRendererSource = """
// RippleRenderer.swift exported snippet
// (trimmed: identical to project version)
"""

private let fragmentFXMetalSource = """
// FragmentFX.metal exported snippet
// (trimmed: identical to project version)
"""


