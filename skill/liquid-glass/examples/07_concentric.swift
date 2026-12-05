// Technique: corners concentric with the container, with a minimum for the standalone case.
// The palette floats above content (a canvas, a map); it is not a card in a scrolling list.
import SwiftUI

struct FloatingPalette: View {
    var proceed: () -> Void
    var body: some View {
        VStack {
            Text("Options")
            Button(action: proceed) {
                Text("Continue")
                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                    .background(.tint.opacity(0.3),
                                in: ConcentricRectangle(corners: .concentric(minimum: 12), isUniform: true))
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .glassEffect(.regular, in: .rect(cornerRadius: 28))
        .containerShape(.rect(cornerRadius: 28))
    }
}
