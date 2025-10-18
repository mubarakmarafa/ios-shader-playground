import SwiftUI
import MetalKit
import Observation

@Observable final class ParticlesState {
    var strength: Float = 1.2
    var speed: Float = 1.0
    var falloff: Float = 0.5
}

final class ParticlesRenderer: NSObject, MTKInteractable {
    private let context: MetalContext
    private weak var view: MTKView?
    private var computeAttractor: MTLComputePipelineState!
    private var computeFlow: MTLComputePipelineState!
    private var computeRepulse: MTLComputePipelineState!
    private var renderPipeline: MTLRenderPipelineState!
    private var particleBuffer: MTLBuffer!
    private var numParticles: Int = 50_000
    private var lastTime: CFTimeInterval = CACurrentMediaTime()
    private var touch: SIMD2<Float> = .init(0.5, 0.5)
    var mode: Int = 0 // 0 attractor, 1 flow, 2 repulse
    var strength: Float = 1.2
    var falloff: Float = 0.5

    struct SimParams { var target: SIMD2<Float>; var dt: Float; var strength: Float }
    struct TouchParams { var touch: SIMD2<Float>; var falloff: Float; var dt: Float }

    init(context: MetalContext, view: MTKView) {
        self.context = context
        self.view = view
        super.init()
        buildPipelines()
        allocateParticles()
    }

    private func buildPipelines() {
        let lib = context.defaultLibrary
        computeAttractor = try! context.device.makeComputePipelineState(function: lib.makeFunction(name: "attractor")!)
        computeFlow = try! context.device.makeComputePipelineState(function: lib.makeFunction(name: "flowField")!)
        computeRepulse = try! context.device.makeComputePipelineState(function: lib.makeFunction(name: "touchRepulse")!)

        let desc = MTLRenderPipelineDescriptor()
        desc.colorAttachments[0].pixelFormat = .bgra8Unorm
        desc.vertexFunction = lib.makeFunction(name: "fullscreenVertex")
        desc.fragmentFunction = lib.makeFunction(name: "rippleFragment") // simple color
        renderPipeline = try! context.device.makeRenderPipelineState(descriptor: desc)
    }

    private func allocateParticles() {
        particleBuffer = context.device.makeBuffer(length: MemoryLayout<SIMD4<Float>>.stride * numParticles, options: .storageModeShared)
        let ptr = particleBuffer.contents().bindMemory(to: SIMD4<Float>.self, capacity: numParticles)
        for i in 0..<numParticles {
            let x = Float.random(in: 0...1)
            let y = Float.random(in: 0...1)
            ptr[i] = SIMD4<Float>(x, y, 0, 0)
        }
    }

    func handleTouch(_ locationInView: CGPoint, view: MTKView) {
        let x = Float(locationInView.x / view.bounds.width)
        let y = Float(1.0 - locationInView.y / view.bounds.height)
        touch = SIMD2<Float>(x, y)
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        guard let drawable = view.currentDrawable,
              let rpd = view.currentRenderPassDescriptor,
              let commandBuffer = context.commandQueue.makeCommandBuffer() else { return }

        let now = CACurrentMediaTime()
        let dt = Float(now - lastTime)
        lastTime = now

        // Compute step
        if let encoder = commandBuffer.makeComputeCommandEncoder() {
            switch mode {
            case 0:
                encoder.setComputePipelineState(computeAttractor)
                var p = SimParams(target: touch, dt: dt, strength: strength)
                encoder.setBytes(&p, length: MemoryLayout<SimParams>.stride, index: 1)
            case 1:
                encoder.setComputePipelineState(computeFlow)
                var p = SimParams(target: .zero, dt: dt, strength: 0)
                encoder.setBytes(&p, length: MemoryLayout<SimParams>.stride, index: 1)
            default:
                encoder.setComputePipelineState(computeRepulse)
                var p = TouchParams(touch: touch, falloff: falloff, dt: dt)
                encoder.setBytes(&p, length: MemoryLayout<TouchParams>.stride, index: 1)
            }
            encoder.setBuffer(particleBuffer, offset: 0, index: 0)
            let grid = MTLSize(width: numParticles, height: 1, depth: 1)
            let tg = MTLSize(width: min(computeAttractor.maxTotalThreadsPerThreadgroup, 256), height: 1, depth: 1)
            encoder.dispatchThreads(grid, threadsPerThreadgroup: tg)
            encoder.endEncoding()
        }

        // Render pass (placeholder: full-screen; proper point rendering could be added)
        if let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: rpd) {
            encoder.setRenderPipelineState(renderPipeline)
            encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
            encoder.endEncoding()
        }

        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}

struct AttractorParticlesDemo: Demo {
    let id = "attractor"
    let title = "Attractor"
    let summary = "Particle gravity well"
    let category: DemoCategory = .compute
    let state = ParticlesState()

    func makeContentView() -> AnyView {
        AnyView(
            MetalView { ctx, view in
                let r = ParticlesRenderer(context: ctx, view: view)
                r.mode = 0
                r.strength = state.strength
                return r
            }
            .ignoresSafeArea()
        )
    }

    func makeDebugPanel() -> AnyView? {
        AnyView(
            VStack(alignment: .leading, spacing: 12) {
                Text("Attractor Controls").font(.headline)
                HStack { Text("Strength"); Slider(value: Binding(get: { Double(state.strength) }, set: { state.strength = Float($0) }), in: 0...4) }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(.ultraThinMaterial)
        )
    }

    var exportItems: [ExportItem] { [] }
}

struct FlowFieldParticlesDemo: Demo {
    let id = "flowField"
    let title = "Flow Field"
    let summary = "Curl-like noise field"
    let category: DemoCategory = .compute
    let state = ParticlesState()

    func makeContentView() -> AnyView {
        AnyView(
            MetalView { ctx, view in
                let r = ParticlesRenderer(context: ctx, view: view)
                r.mode = 1
                return r
            }
            .ignoresSafeArea()
        )
    }

    func makeDebugPanel() -> AnyView? {
        AnyView(EmptyView())
    }

    var exportItems: [ExportItem] { [] }
}

struct TouchRepulsionParticlesDemo: Demo {
    let id = "touchRepel"
    let title = "Touch Repulsion"
    let summary = "Particles repel on touch"
    let category: DemoCategory = .compute
    let state = ParticlesState()

    func makeContentView() -> AnyView {
        AnyView(
            MetalView { ctx, view in
                let r = ParticlesRenderer(context: ctx, view: view)
                r.mode = 2
                r.falloff = state.falloff
                return r
            }
            .ignoresSafeArea()
        )
    }

    func makeDebugPanel() -> AnyView? {
        AnyView(
            VStack(alignment: .leading, spacing: 12) {
                Text("Repulsion Controls").font(.headline)
                HStack { Text("Falloff"); Slider(value: Binding(get: { Double(state.falloff) }, set: { state.falloff = Float($0) }), in: 0.05...2) }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(.ultraThinMaterial)
        )
    }

    var exportItems: [ExportItem] { [] }
}


