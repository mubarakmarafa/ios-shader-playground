import SwiftUI
import MetalKit

struct FragmentFXPage: View {
    var body: some View {
        MetalView { ctx, view in
            // Default page renderer; individual demos override their own
            RippleRenderer(context: ctx, view: view)
        }
        .ignoresSafeArea()
        .onAppear {
            // Ensure the default texture is loaded at startup via the context
            _ = TextureLoader.shared // initialize
        }
    }
}


