import SwiftUI

enum DemoCategory: String, CaseIterable, Identifiable {
    case fragmentFX = "Fragment FX"
    case compute = "Compute Particles"
    case uiMesh = "UI + Mesh"

    var id: String { rawValue }
    var title: String { rawValue }
}

struct ExportItem: Identifiable {
    let id: String
    let fileName: String
    let contents: String
}

protocol Demo: Identifiable {
    var id: String { get }
    var title: String { get }
    var summary: String { get }
    var category: DemoCategory { get }
    func makeContentView() -> AnyView
    func makeDebugPanel() -> AnyView?
    var exportItems: [ExportItem] { get }
}


