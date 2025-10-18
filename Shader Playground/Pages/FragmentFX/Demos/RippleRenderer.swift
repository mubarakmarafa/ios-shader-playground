import MetalKit

final class RippleRenderer: NSObject, MTKInteractable {
    private let context: MetalContext
    private weak var view: MTKView?
    private var pipeline: MTLRenderPipelineState!
    private var texture: MTLTexture?
    private var startTime: CFTimeInterval = CACurrentMediaTime()
    private var touch: SIMD2<Float> = SIMD2<Float>(0.5, 0.5)
    private var uniformsBuffer: MTLBuffer!
    var amplitude: Float = 0.15
    var frequency: Float = 12.0

    struct Uniforms {
        var time: Float
        var touch: SIMD2<Float>
        var amplitude: Float
        var frequency: Float
    }

    init(context: MetalContext, view: MTKView) {
        self.context = context
        self.view = view
        super.init()
        buildPipeline()
        allocateBuffers()
    }

    private func buildPipeline() {
        let desc = MTLRenderPipelineDescriptor()
        desc.colorAttachments[0].pixelFormat = .bgra8Unorm_srgb
        desc.vertexFunction = context.defaultLibrary.makeFunction(name: "fullscreenVertex")
        desc.fragmentFunction = context.defaultLibrary.makeFunction(name: "rippleFragment")
        do {
            pipeline = try context.device.makeRenderPipelineState(descriptor: desc)
        } catch {
            fatalError("Pipeline error: \(error)")
        }
        texture = TextureLoader.shared.imageTexture
    }

    private func allocateBuffers() {
        uniformsBuffer = context.device.makeBuffer(length: MemoryLayout<Uniforms>.stride, options: .storageModeShared)
    }

    func handleTouch(_ locationInView: CGPoint, view: MTKView) {
        // Normalize to [0,1] with origin top-left to feel natural for taps
        let x = Float(locationInView.x / view.bounds.width)
        let y = Float(locationInView.y / view.bounds.height)
        touch = SIMD2<Float>(x, 1.0 - y)
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        guard let drawable = view.currentDrawable,
              let rpd = view.currentRenderPassDescriptor,
              let commandBuffer = context.commandQueue.makeCommandBuffer(),
              let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: rpd) else { return }

        var uniforms = Uniforms(
            time: Float(CACurrentMediaTime() - startTime),
            touch: touch,
            amplitude: amplitude,
            frequency: frequency
        )
        memcpy(uniformsBuffer.contents(), &uniforms, MemoryLayout<Uniforms>.stride)

        encoder.setRenderPipelineState(pipeline)
        encoder.setFragmentBuffer(uniformsBuffer, offset: 0, index: 0)
        if let texture = texture {
            encoder.setFragmentTexture(texture, index: 0)
        }
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        encoder.endEncoding()

        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}


