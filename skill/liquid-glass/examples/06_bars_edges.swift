// Technique: custom bars join the scroll edge effect (safeAreaBar), no opaque bar backgrounds;
// hero content extends under a sidebar with backgroundExtensionEffect.
import SwiftUI

struct LayersPanel: View {
    var add: () -> Void
    var body: some View {
        List(0..<40, id: \.self) { Text("Layer \($0)") }
            .safeAreaBar(edge: .top) {
                HStack {
                    Text("Layers").font(.headline)
                    Spacer()
                    Button("Add", systemImage: "plus", action: add).buttonStyle(.glass)
                }
                .padding(.horizontal)
            }
        // No scrollEdgeEffectStyle: the automatic style is the one to ship. The bare title is
        // not inside a glass control, and with .soft rows stay faintly readable behind it.
    }
}

struct Library: View {
    var body: some View {
        NavigationSplitView {
            List(0..<10, id: \.self) { Text("Album \($0)") }
        } detail: {
            ScrollView {
                Image(systemName: "photo")
                    .resizable().scaledToFill().frame(height: 300)
                    .backgroundExtensionEffect()      // on the image: it continues under the sidebar
                    .overlay(alignment: .bottomLeading) { Text("Title").font(.largeTitle).padding() }
            }
        }
    }
}
