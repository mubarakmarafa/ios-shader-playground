import MetalKit

final class MetalContext {
    static let shared = MetalContext()

    let device: MTLDevice
    let commandQueue: MTLCommandQueue
    let defaultLibrary: MTLLibrary

    private init() {
        guard let device = MTLCreateSystemDefaultDevice() else {
            fatalError("Metal is not supported on this device")
        }
        self.device = device
        guard let queue = device.makeCommandQueue() else {
            fatalError("Failed to create command queue")
        }
        self.commandQueue = queue
        do {
            self.defaultLibrary = try device.makeDefaultLibrary(bundle: .main)
        } catch {
            fatalError("Failed to load default Metal library: \(error)")
        }
    }
}


