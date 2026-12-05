// Technique: a custom glass control. One glass surface for the control; the selection is a fill
// inside it (no second glass on top).
// A mode choice like this one should be `Picker` with `.pickerStyle(.segmented)`. It is used here
// only because it is short: reach for this technique when no system control fits.
import SwiftUI

struct ModePicker: View {
    enum Mode: CaseIterable, Identifiable {
        case move, rotate, scale
        var id: Self { self }
        var title: LocalizedStringKey {
            switch self {
            case .move: "Move"
            case .rotate: "Rotate"
            case .scale: "Scale"
            }
        }
    }
    @Binding var mode: Mode
    @Namespace private var selection
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Mode.allCases) { item in
                Button {
                    // Reduce Motion: the selection changes without sliding.
                    withAnimation(reduceMotion ? nil : .snappy) { mode = item }
                } label: {
                    Text(item.title)
                        .padding(.horizontal, 14)
                        .frame(minHeight: 36)
                        .background {
                            if mode == item {
                                Capsule().fill(.tint.opacity(0.25))
                                    .matchedGeometryEffect(id: "sel", in: selection)
                            }
                        }
                        .contentShape(.capsule)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(mode == item ? .isSelected : [])
            }
        }
        .padding(4)
        .glassEffect(.regular.interactive(), in: .capsule)   // after layout and appearance modifiers
    }
}

struct FloatingActions: View {
    var isRecording: Bool
    var cancel: () -> Void
    var apply: () -> Void
    var body: some View {
        HStack {
            // System button styles first. One prominent action in the group.
            Button("Cancel", action: cancel).buttonStyle(.glass)
            Button("Apply", action: apply).buttonStyle(.glassProminent)
            if isRecording {
                // A status that floats above content, tinted because the tint carries the state.
                Label("Recording", systemImage: "record.circle")
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .glassEffect(.regular.tint(.red))
            }
        }
    }
}
