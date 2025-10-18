//
//  ContentView.swift
//  Shader Playground
//
//  Created by Mubarak Marafa on 18/10/2025.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedCategory: DemoCategory? = .fragmentFX
    @State private var selectedDemoId: String? = DemoRegistry.demos(in: .fragmentFX).first?.id

    var body: some View {
        NavigationSplitView {
            SidebarView(selectedCategory: $selectedCategory)
        } content: {
            DemoListView(category: selectedCategory, selectedDemoId: $selectedDemoId)
        } detail: {
            DemoDetailView(demoId: selectedDemoId)
        }
    }
}

#Preview {
    ContentView()
}
