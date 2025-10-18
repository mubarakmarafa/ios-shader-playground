import SwiftUI

struct PlaygroundCategory: Identifiable, Hashable {
    let id: String
    let title: String
}

struct DemoItem: Identifiable, Hashable {
    let id: String
    let title: String
    let summary: String
    let placeholderControls: [PlaceholderControl]
}

struct PlaceholderControl: Identifiable, Hashable {
    enum Kind: Hashable {
        case slider(label: String, value: Float)
        case toggle(label: String, isOn: Bool)
    }
    let id: String
    let kind: Kind
}

enum PlaygroundModel {
    static let categories: [PlaygroundCategory] = [
        .init(id: "fragment", title: "Fragment FX"),
        .init(id: "compute", title: "Compute Particles"),
        .init(id: "ui-mesh", title: "UI + Mesh"),
    ]

    static let demosByCategory: [PlaygroundCategory: [DemoItem]] = {
        let rip = DemoItem(
            id: "ripple",
            title: "Ripple",
            summary: "Touch-driven ripple distortion on image",
            placeholderControls: [
                PlaceholderControl(id: "amp", kind: .slider(label: "Amplitude", value: 0.5)),
                PlaceholderControl(id: "freq", kind: .slider(label: "Frequency", value: 2.0)),
            ]
        )
        let swirl = DemoItem(
            id: "swirl",
            title: "Swirl",
            summary: "Radial swirl warp around center",
            placeholderControls: [
                PlaceholderControl(id: "strength", kind: .slider(label: "Strength", value: 0.7)),
                PlaceholderControl(id: "radius", kind: .slider(label: "Radius", value: 0.4)),
            ]
        )
        let lut = DemoItem(
            id: "colorLUT",
            title: "Color LUT",
            summary: "3D LUT tone mapping",
            placeholderControls: [
                PlaceholderControl(id: "intensity", kind: .slider(label: "Intensity", value: 0.8)),
            ]
        )

        let fragment = [rip, swirl, lut]

        let attract = DemoItem(
            id: "attractor",
            title: "Attractor",
            summary: "Particle gravity well",
            placeholderControls: [
                PlaceholderControl(id: "strength", kind: .slider(label: "Strength", value: 1.2)),
            ]
        )
        let flow = DemoItem(
            id: "flowField",
            title: "Flow Field",
            summary: "Curl noise field",
            placeholderControls: [
                PlaceholderControl(id: "speed", kind: .slider(label: "Speed", value: 0.6)),
            ]
        )
        let repel = DemoItem(
            id: "touchRepel",
            title: "Touch Repulsion",
            summary: "Particles repel on touch",
            placeholderControls: [
                PlaceholderControl(id: "falloff", kind: .slider(label: "Falloff", value: 0.5)),
            ]
        )

        let compute = [attract, flow, repel]

        let meshType = DemoItem(
            id: "meshTyping",
            title: "Mesh Typing",
            summary: "MeshGradient responds to typing",
            placeholderControls: [
                PlaceholderControl(id: "magnitude", kind: .slider(label: "Magnitude", value: 0.5)),
            ]
        )
        let textDist = DemoItem(
            id: "textDistortion",
            title: "Text Distortion",
            summary: "Shader displacement of glyphs",
            placeholderControls: [
                PlaceholderControl(id: "noise", kind: .slider(label: "Noise", value: 0.4)),
            ]
        )
        let bloom = DemoItem(
            id: "bloomGlow",
            title: "Bloom Glow",
            summary: "Thresholded glow over UI",
            placeholderControls: [
                PlaceholderControl(id: "threshold", kind: .slider(label: "Threshold", value: 0.75)),
            ]
        )

        let uiMesh = [meshType, textDist, bloom]

        var dict: [PlaygroundCategory: [DemoItem]] = [:]
        dict[categories[0]] = fragment
        dict[categories[1]] = compute
        dict[categories[2]] = uiMesh
        return dict
    }()
}


