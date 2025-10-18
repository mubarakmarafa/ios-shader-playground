import MetalKit
import UIKit

final class TextureLoader {
    static let shared = TextureLoader()
    private(set) var imageTexture: MTLTexture?

    private init() {
        loadDefault()
    }

    private func loadDefault() {
        let textureLoader = MTKTextureLoader(device: MetalContext.shared.device)
        if let uiImage = UIImage(named: "SampleImage"), let cg = uiImage.cgImage {
            imageTexture = try? textureLoader.newTexture(cgImage: cg, options: [
                MTKTextureLoader.Option.SRGB : true
            ])
        }
        if imageTexture == nil {
            // Fallback: create a tiny 1x1 mid-gray texture
            let desc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: 1, height: 1, mipmapped: false)
            imageTexture = MetalContext.shared.device.makeTexture(descriptor: desc)
            var px: UInt32 = 0xFFB0B0B0
            imageTexture?.replace(region: MTLRegionMake2D(0, 0, 1, 1), mipmapLevel: 0, withBytes: &px, bytesPerRow: 4)
        }
    }
}


