import SwiftUI

struct BloomGlowDemo: Demo {
    let id = "bloomGlow"
    let title = "Bloom Glow"
    let summary = "Thresholded glow over content"
    let category: DemoCategory = .uiMesh
    @State private var threshold: Double = 0.75

    func makeContentView() -> AnyView {
        AnyView(
            ZStack {
                LinearGradient(colors: [.black, .purple, .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
                VStack(spacing: 24) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 120))
                        .foregroundStyle(.white)
                    Text("Bloom Glow")
                        .font(.system(size: 54, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
            .compositingGroup()
            .blur(radius: threshold * 20)
            .overlay(
                ZStack {
                    Color.clear
                }
                .blendMode(.plusLighter)
            )
            .ignoresSafeArea()
        )
    }

    func makeDebugPanel() -> AnyView? {
        AnyView(
            VStack(alignment: .leading, spacing: 12) {
                Text("Bloom Glow").font(.headline)
                HStack { Text("Threshold"); Slider(value: $threshold, in: 0...1) }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(.ultraThinMaterial)
        )
    }

    var exportItems: [ExportItem] { [] }
}


