// Technique: one container per cluster; expanding actions morph out of the trigger.
// iOS/iPadOS/macOS/tvOS/watchOS 26+. Not visionOS.
import SwiftUI

struct ToolCluster: View {
    @State private var isExpanded = false
    @Namespace private var glass
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        // Container spacing equal to the stack spacing: separate shapes at rest, close enough for
        // the inserted ones to grow out of their neighbour. Tune on a device.
        GlassEffectContainer(spacing: 12) {
            HStack(spacing: 12) {
                if isExpanded {
                    ForEach(["pencil", "eraser", "lasso"], id: \.self) { name in
                        Button { } label: {
                            Image(systemName: name).frame(width: 44, height: 44)
                        }
                        .buttonStyle(.plain)
                        .glassEffect(.regular.interactive(), in: .circle)
                        .glassEffectID(name, in: glass)
                        .accessibilityLabel(name.capitalized)   // localize in a real app
                        // Near the trigger: geometry is matched. Far away: use .materialize.
                        .glassEffectTransition(.matchedGeometry)
                    }
                }
                Button {
                    // Morphs only run inside an animation. Under Reduce Motion keep an animation,
                    // without the bounce.
                    withAnimation(reduceMotion ? .default : .bouncy) { isExpanded.toggle() }
                } label: {
                    Image(systemName: isExpanded ? "xmark" : "plus").frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .glassEffect(.regular.interactive(), in: .circle)
                .glassEffectID("toggle", in: glass)
                .accessibilityLabel(isExpanded ? "Close tools" : "Tools")
            }
        }
    }
}
