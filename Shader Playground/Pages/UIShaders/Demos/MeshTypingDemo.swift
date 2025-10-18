import SwiftUI

struct MeshTypingDemo: Demo {
    let id = "meshTyping"
    let title = "Mesh Typing"
    let summary = "MeshGradient responds to typing"
    let category: DemoCategory = .uiMesh
    @State private var text: String = ""
    @State private var magnitude: CGFloat = 0.5

    func makeContentView() -> AnyView {
        AnyView(
            VStack(spacing: 16) {
                MeshGradient(width: 3, height: 3, points: points(), colors: colors())
                    .hueRotation(.degrees(Double(text.count) * 6.0))
                    .animation(.easeInOut(duration: 0.2), value: text)
                    .ignoresSafeArea()
                TextField("Type…", text: Binding(get: { text }, set: { text = $0 }))
                    .textFieldStyle(.roundedBorder)
                    .padding()
            }
        )
    }

    func makeDebugPanel() -> AnyView? {
        AnyView(
            VStack(alignment: .leading, spacing: 12) {
                Text("Mesh Controls").font(.headline)
                HStack { Text("Magnitude"); Slider(value: $magnitude, in: 0...1) }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(.ultraThinMaterial)
        )
    }

    var exportItems: [ExportItem] { [] }

    private func points() -> [SIMD2<Float>] {
        let base: [SIMD2<Float>] = [
            .init(0.1, 0.1), .init(0.5, 0.1), .init(0.9, 0.1),
            .init(0.1, 0.5), .init(0.5, 0.5), .init(0.9, 0.5),
            .init(0.1, 0.9), .init(0.5, 0.9), .init(0.9, 0.9),
        ]
        let wiggle = sin(Float(text.count)) * Float(magnitude) * 0.05
        return base.map { SIMD2<Float>($0.x + wiggle, $0.y - wiggle) }
    }

    private func colors() -> [Color] {
        [
            .blue, .purple, .pink,
            .teal, .indigo, .orange,
            .mint, .yellow, .red
        ]
    }
}


