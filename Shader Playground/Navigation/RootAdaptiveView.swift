import SwiftUI

struct RootAdaptiveView: View {
    @Environment(\.horizontalSizeClass) private var hSize
    @State private var selectedCategory: DemoCategory? = .fragmentFX
    @State private var selectedDemoId: String? = DemoRegistry.demos(in: .fragmentFX).first?.id

    var body: some View {
        if hSize == .compact {
            NavigationStack {
                List(DemoRegistry.categories, id: \.self) { category in
                    NavigationLink(category.title) {
                        List(DemoRegistry.demos(in: category), id: \.id) { demo in
                            NavigationLink(demo.title) {
                                DemoDetailView(demoId: demo.id)
                            }
                        }
                        .navigationTitle(category.title)
                    }
                }
                .navigationTitle("Shader Playground")
            }
        } else {
            ContentView()
        }
    }
}


