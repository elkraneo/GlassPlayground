// Technique: let the system adapt the glass; adapt only what is yours (motion, content contrast).
// A status that floats above content (render progress over a canvas).
import SwiftUI

struct StatusPill: View {
    var isBusy: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Label(isBusy ? "Rendering" : "Ready", systemImage: isBusy ? "hourglass" : "checkmark")
            .foregroundStyle(.primary)       // check the real contrast on your backdrops, light and dark
            .padding(.horizontal, 12).padding(.vertical, 8)
            // No swap to .identity or a material under Reduce Transparency or Increase Contrast:
            // the system changes the glass itself.
            .glassEffect()
            // Reduce Motion: a short dissolve in place of the symbol animation.
            .contentTransition(reduceMotion ? .opacity : .symbolEffect(.replace))
            .animation(reduceMotion ? .easeInOut(duration: 0.15) : .smooth, value: isBusy)
            .accessibilityElement(children: .combine)
    }
}
