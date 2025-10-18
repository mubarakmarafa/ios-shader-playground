import MetalKit

final class ColorLUTRenderer: NSObject, MTKInteractable {
    private let context: MetalContext
    private weak var view: MTKView?
    private var pipeline: MTLRenderPipelineState!
    private var texture: MTLTexture?
    private var startTime: CFTimeInterval = CACurrentMediaTime()
    private var uniformsBuffer: MTLBuffer!

    struct Uniforms {
        var time: Float
        var intensity: Float
    }

    var intensity: Float = 0.8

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
        desc.fragmentFunction = context.defaultLibrary.makeFunction(name: "colorLUTFragment")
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

    func handleTouch(_ locationInView: CGPoint, view: MTKView) {}
    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        guard let drawable = view.currentDrawable,
              let rpd = view.currentRenderPassDescriptor,
              let commandBuffer = context.commandQueue.makeCommandBuffer(),
              let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: rpd) else { return }

        var uniforms = Uniforms(
            time: Float(CACurrentMediaTime() - startTime),
            intensity: intensity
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


