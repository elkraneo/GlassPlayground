// Technique: let the bar group; split with spacers; remove the shared background per item.
// Three intended groups when there is room (undo/redo, share, Done) plus one item without glass.
// iOS/iPadOS/macOS 26+ (ToolbarSpacer and sharedBackgroundVisibility do not exist on tvOS or watchOS).
import SwiftUI

struct EditorToolbar: View {
    var body: some View {
        NavigationStack {
            Color.clear
                .toolbar {
                    ToolbarItemGroup(placement: .primaryAction) {
                        Button("Undo", systemImage: "arrow.uturn.backward") { }
                        Button("Redo", systemImage: "arrow.uturn.forward") { }
                    }
                    ToolbarSpacer(.fixed, placement: .primaryAction)
                    ToolbarItem(placement: .primaryAction) {
                        Button("Share", systemImage: "square.and.arrow.up") { }
                            .badge(2)
                    }
                    ToolbarItem(placement: .primaryAction) {
                        Image(systemName: "checkmark.icloud")   // status, not a control: no glass, so not a group
                            .accessibilityLabel("Synced")
                    }
                    .sharedBackgroundVisibility(.hidden)
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done", systemImage: "checkmark", role: .confirm) { }
                    }
                }
        }
    }
}
