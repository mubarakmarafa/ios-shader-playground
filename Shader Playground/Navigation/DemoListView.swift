import SwiftUI

struct DemoListView: View {
    var category: DemoCategory?
    @Binding var selectedDemoId: String?

    var body: some View {
        if let category = category {
            let demos = DemoRegistry.demos(in: category)
            List(selection: $selectedDemoId) {
                ForEach(demos, id: \.id) { demo in
                    VStack(alignment: .leading) {
                        Text(demo.title)
                        Text(demo.summary)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .tag(demo.id as String?)
                }
            }
            .navigationTitle(category.title)
        } else {
            ContentUnavailableView("Select a Category", systemImage: "sidebar.leading")
        }
    }
}


