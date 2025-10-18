import SwiftUI

struct SidebarView: View {
    @Binding var selectedCategory: DemoCategory?

    var body: some View {
        List(DemoRegistry.categories, id: \.self, selection: $selectedCategory) { category in
            Text(category.title)
        }
        .navigationTitle("Shader Playground")
    }
}


