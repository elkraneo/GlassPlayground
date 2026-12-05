// Technique: several views, one glass shape (glassEffectUnion). Same Glass, same shape, same id.
import SwiftUI

struct ZoomStepper: View {
    var zoomIn: () -> Void
    var zoomOut: () -> Void
    @Namespace private var glass
    var body: some View {
        GlassEffectContainer {
            VStack(spacing: 0) {
                button("Zoom In", "plus", action: zoomIn)
                button("Zoom Out", "minus", action: zoomOut)
            }
        }
    }

    private func button(_ title: LocalizedStringKey, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            // Size and hit shape belong to the label, so the whole 44 pt square is the target.
            Image(systemName: symbol).frame(width: 44, height: 44).contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 16))
        .glassEffectUnion(id: "zoom", namespace: glass)
    }
}
