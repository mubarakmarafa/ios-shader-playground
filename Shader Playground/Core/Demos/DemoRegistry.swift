import SwiftUI

enum DemoRegistry {
    private static var cache: [String: any Demo] = [:]
    static var all: [Demo] {
        [
            RippleDemo(),
            SwirlDemo(),
            AttractorParticlesDemo(),
            FlowFieldParticlesDemo(),
            TouchRepulsionParticlesDemo(),
            MeshTypingDemo(),
            TextDistortionDemo(),
            BloomGlowDemo(),
        ]
    }

    static var categories: [DemoCategory] { DemoCategory.allCases }

    static func demos(in category: DemoCategory) -> [Demo] {
        all.filter { $0.category == category }
    }

    static func instance(for id: String) -> (any Demo)? {
        if let d = cache[id] { return d }
        guard let created = all.first(where: { $0.id == id }) else { return nil }
        cache[id] = created
        return created
    }
}


