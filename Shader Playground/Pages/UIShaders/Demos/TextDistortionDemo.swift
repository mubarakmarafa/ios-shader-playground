import SwiftUI

struct TextDistortionDemo: Demo {
    let id = "textDistortion"
    let title = "Text Distortion"
    let summary = "Shader displacement of text"
    let category: DemoCategory = .uiMesh
    @State private var noise: Double = 0.4

    func makeContentView() -> AnyView {
        AnyView(
            Text("Shader Playground")
                .font(.system(size: 64, weight: .bold, design: .rounded))
                .padding()
                .overlay(
                    LinearGradient(colors: [.clear, .white.opacity(0.12), .clear], startPoint: .top, endPoint: .bottom)
                        .blendMode(.screen)
                        .offset(y: CGFloat(sin(noise) * 20))
                        .animation(.linear(duration: 2).repeatForever(autoreverses: true), value: noise)
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        )
    }

    func makeDebugPanel() -> AnyView? {
        AnyView(
            VStack(alignment: .leading, spacing: 12) {
                Text("Text Distortion").font(.headline)
                HStack { Text("Noise"); Slider(value: $noise, in: 0...2) }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(.ultraThinMaterial)
        )
    }

    var exportItems: [ExportItem] { [] }
}


