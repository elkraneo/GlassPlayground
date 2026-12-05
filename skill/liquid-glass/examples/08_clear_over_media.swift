// Technique: clear glass only over media, with bold bright symbols; never mixed with regular in
// one group. For standard playback, AVKit's controls already do this.
import SwiftUI

struct PlayerControls: View {
    private let actions: [(title: LocalizedStringKey, symbol: String)] =
        [("Back", "backward.fill"), ("Play", "play.fill"), ("Forward", "forward.fill")]

    var body: some View {
        ZStack(alignment: .bottom) {
            // Stands in for bright media.
            LinearGradient(colors: [.yellow, .orange, .white], startPoint: .top, endPoint: .bottom)
            // Bright media: Apple suggests a 35% dark dimming layer. Dark media needs none, and the
            // dimming can be limited to the area under the controls.
            LinearGradient(colors: [.clear, .black.opacity(0.35)], startPoint: .center, endPoint: .bottom)
                .allowsHitTesting(false)
            GlassEffectContainer(spacing: 16) {
                HStack(spacing: 16) {
                    ForEach(actions, id: \.symbol) { action in
                        Button { } label: {
                            Image(systemName: action.symbol).font(.title2.bold()).frame(width: 52, height: 52)
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(.white)
                        .glassEffect(.clear.interactive(), in: .circle)
                        .accessibilityLabel(action.title)
                    }
                }
            }
            .padding()
        }
    }
}
