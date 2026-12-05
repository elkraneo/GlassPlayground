import SwiftUI

// MARK: Morphing

struct MorphDemo: View {
    enum Transition: String, CaseIterable, Identifiable {
        case matchedGeometry = "Matched geometry", materialize = "Materialize"
        var id: Self { self }
        var value: GlassEffectTransition { self == .matchedGeometry ? .matchedGeometry : .materialize }
    }
    struct Tool: Identifiable { let id: String; let title: LocalizedStringKey }

    @State private var isExpanded = false
    @State private var selectedTool = "none"
    @State private var isSlow = true
    @State private var transition = Transition.matchedGeometry
    @Namespace private var glass
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let tools = [
        Tool(id: "pencil", title: "Pencil"), Tool(id: "eraser", title: "Eraser"), Tool(id: "lasso", title: "Lasso"),
    ]

    var body: some View {
        DemoScroll(action: "Tap Expand, then Collapse. Keep Slow motion on the first time.",
                   look: transition == .matchedGeometry
                       ? "Without the morph, three circles simply appear. With it, the new shapes grow out of the glass next to them as one liquid shape, separate, and flow back."
                       : "Without the morph, three circles simply appear. With Materialize, each shape appears in place, the glass forming around it, with no travel.") {
            Compare {
                Stage(.dont, "when a morph is wanted: glassEffect on each view, no container, no IDs") {
                    row(morphs: false)
                }
                Stage(.good, "one GlassEffectContainer, glassEffectID on every shape, change inside withAnimation") {
                    GlassEffectContainer(spacing: 30) { row(morphs: true) }
                }
            }
            Button(isExpanded ? "Collapse" : "Expand", systemImage: isExpanded ? "minus" : "plus") { toggleButtonTapped() }
                .transaction { $0.animation = nil }   // the label switches at once; only the glass animates
                .buttonStyle(.borderedProminent).controlSize(.large)
            OptionsCard {
                LabeledContent("Selected tool", value: selectedTool)
                Toggle("Slow motion (off with Reduce Motion)", isOn: $isSlow)
                Picker("Transition under Do", selection: $transition.animation(nil)) {
                    ForEach(Transition.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                Text("Matched geometry is the default for a shape that appears near another one in the same container. Materialize is for shapes that appear far from any other.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .task { await Autoplay.run { toggleButtonTapped() } }
    }

    private func row(morphs: Bool) -> some View {
        HStack(spacing: 16) {
            if isExpanded {
                ForEach(tools) { tool in
                    Button { selectedTool = tool.id } label: { IconLabel(title: tool.title, systemImage: tool.id) }
                        .buttonStyle(.plain)
                        .glassEffect(.regular.interactive(), in: .circle)
                        .modifier(MorphParts(isOn: morphs, id: tool.id, transition: transition.value, namespace: glass))
                }
            }
            Button { toggleButtonTapped() } label: {
                IconLabel(title: isExpanded ? "Collapse" : "Expand", systemImage: isExpanded ? "xmark" : "plus")
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .circle)
            .modifier(MorphParts(isOn: morphs, id: "toggle", transition: .matchedGeometry, namespace: glass))
        }
    }

    private func toggleButtonTapped() {
        withAnimation(Pace.animation(isSlow: isSlow, reduceMotion: reduceMotion)) { isExpanded.toggle() }
    }
}

/// The two modifiers that make a glass shape take part in a morph.
private struct MorphParts: ViewModifier {
    let isOn: Bool
    let id: String
    let transition: GlassEffectTransition
    let namespace: Namespace.ID

    func body(content: Content) -> some View {
        if isOn {
            content.glassEffectID(id, in: namespace).glassEffectTransition(transition)
        } else {
            content
        }
    }
}

// MARK: Merging and spacing

struct SpacingDemo: View {
    // `-distance 10 -spacing 60` set the sliders at launch, for review captures.
    @State private var distance = Self.launchValue("distance") ?? 14
    @State private var spacing = Self.launchValue("spacing") ?? 40

    private static func launchValue(_ key: String) -> Double? {
        guard let text = UserDefaults.standard.string(forKey: key), let value = Double(text), value.isFinite else { return nil }
        return min(max(value, 0), key == "spacing" ? 80 : 60)
    }

    var body: some View {
        DemoScroll(action: "Drag Distance slowly from 0 up to 60. Then set it to 20 and drag Container spacing from 0 to 80.",
                   look: "On their own, the circles stay separate shapes, touching at 0. In a container, their edges reach for each other and fuse like drops. Measured with these 52 pt circles on macOS 27.2, that starts when the gap is about half the container spacing; check it here on your device.") {
            Compare {
                Stage(.plain, "On their own: glassEffect on each circle") { circles }
                Stage(.plain, "In a container: the same circles in GlassEffectContainer(spacing:)") {
                    GlassEffectContainer(spacing: spacing) { circles }
                }
            }
            OptionsCard {
                Slider(value: $distance, in: 0...60) { Text("Distance") } minimumValueLabel: { Text("0") } maximumValueLabel: { Text("60") }
                    .accessibilityIdentifier("distance")
                Text("Distance between circles: \(distance, format: .number.precision(.fractionLength(0))) pt")
                    .font(.footnote).foregroundStyle(.secondary)
                Slider(value: $spacing, in: 0...80) { Text("Container spacing") } minimumValueLabel: { Text("0") } maximumValueLabel: { Text("80") }
                    .accessibilityIdentifier("spacing")
                Text("Container spacing: \(spacing, format: .number.precision(.fractionLength(0))) pt")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .task { await Autoplay.run { withAnimation(.linear(duration: 2.5)) { distance = distance > 30 ? 4 : 60 } } }
    }

    private var circles: some View {
        HStack(spacing: distance) {
            ForEach(["scope", "ruler", "angle"], id: \.self) { name in
                Image(systemName: name).font(.title3).frame(width: 52, height: 52)
                    .glassEffect(.regular, in: .circle)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Three glass circles, \(distance, format: .number.precision(.fractionLength(0))) points apart")
    }
}

// MARK: Union

struct UnionDemo: View {
    @Namespace private var glass
    @State private var zoom = 100

    var body: some View {
        DemoScroll(action: "Compare the two zoom controls; tap + and −.",
                   look: "Both are two buttons, 12 pt apart, in a container with spacing 0, so nothing blends by itself. The only difference is the union id: with the same id, namespace, shape and glass, the two buttons share one glass shape.") {
            Compare {
                Stage(.plain, "Without union: two glass shapes") { stepper(union: nil) }
                Stage(.plain, "With glassEffectUnion(id:namespace:): one glass shape") { stepper(union: "zoom") }
            }
            OptionsCard { LabeledContent("Zoom", value: "\(zoom)%") }
        }
    }

    private func stepper(union: String?) -> some View {
        GlassEffectContainer(spacing: 0) {
            VStack(spacing: 12) {
                Button { zoom += 10 } label: { IconLabel(title: "Zoom In", systemImage: "plus") }
                    .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 16))
                    .glassEffectUnion(id: union, namespace: glass)
                Button { zoom = max(10, zoom - 10) } label: { IconLabel(title: "Zoom Out", systemImage: "minus") }
                    .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 16))
                    .glassEffectUnion(id: union, namespace: glass)
            }
            .buttonStyle(.plain)
        }
    }
}

