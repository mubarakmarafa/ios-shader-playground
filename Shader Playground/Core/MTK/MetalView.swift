import SwiftUI
import MetalKit

protocol MTKInteractable: MTKViewDelegate {
    func handleTouch(_ locationInView: CGPoint, view: MTKView)
}

struct MetalView: UIViewRepresentable {
    let makeRenderer: (MetalContext, MTKView) -> MTKInteractable

    func makeUIView(context: Context) -> MTKView {
        let ctx = MetalContext.shared
        let mtkView = MTKView(frame: .zero, device: ctx.device)
        mtkView.colorPixelFormat = .bgra8Unorm_srgb
        mtkView.clearColor = MTLClearColorMake(1.0, 1.0, 1.0, 1.0)
        mtkView.isPaused = false
        mtkView.enableSetNeedsDisplay = false
        mtkView.preferredFramesPerSecond = 60

        let renderer = makeRenderer(ctx, mtkView)
        context.coordinator.renderer = renderer
        mtkView.delegate = renderer

        let pan = UIPanGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.onPan(_:)))
        pan.maximumNumberOfTouches = 1
        mtkView.addGestureRecognizer(pan)

        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.onTap(_:)))
        mtkView.addGestureRecognizer(tap)

        return mtkView
    }

    func updateUIView(_ uiView: MTKView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator: NSObject {
        var renderer: MTKInteractable?

        @objc func onPan(_ gr: UIPanGestureRecognizer) {
            guard let view = gr.view as? MTKView else { return }
            let loc = gr.location(in: view)
            renderer?.handleTouch(loc, view: view)
        }

        @objc func onTap(_ gr: UITapGestureRecognizer) {
            guard let view = gr.view as? MTKView else { return }
            let loc = gr.location(in: view)
            renderer?.handleTouch(loc, view: view)
        }
    }
}


