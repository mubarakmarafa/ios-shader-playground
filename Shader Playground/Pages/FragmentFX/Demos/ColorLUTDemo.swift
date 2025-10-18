import SwiftUI
import Observation

@Observable final class ColorLUTState {
    var intensity: Float = 0.8
}

struct ColorLUTDemo: Demo {
    let id = "colorLUT"
    let title = "Color LUT"
    let summary = "Tone mapping with LUT"
    let category: DemoCategory = .fragmentFX
    let state = ColorLUTState()

    func makeContentView() -> AnyView {
        AnyView(
            MetalView { ctx, view in
                let r = ColorLUTRenderer(context: ctx, view: view)
                r.intensity = state.intensity
                return r
            }
            .id("colorlut-\(state.intensity)")
            .ignoresSafeArea()
        )
    }

    func makeDebugPanel() -> AnyView? {
        AnyView(
            VStack(alignment: .leading, spacing: 12) {
                Text("Color LUT Controls").font(.headline)
                HStack { Text("Intensity"); Slider(value: Binding(get: { Double(state.intensity) }, set: { state.intensity = Float($0) }), in: 0...1) }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(.ultraThinMaterial)
        )
    }

    var exportItems: [ExportItem] {
        [
            ExportItem(id: "colorlut-swift", fileName: "ColorLUTRenderer.swift", contents: "// see project"),
            ExportItem(id: "fragmentfx-metal", fileName: "FragmentFX.metal", contents: "// see project"),
        ]
    }
}


