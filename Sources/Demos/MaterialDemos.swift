import SwiftUI

// MARK: Variants and size

struct VariantsDemo: View {
    var body: some View {
        DemoScroll(action: "Watch each pill as the light half, the dark half and the colour band slide under it. Press and hold the two circles.",
                   look: "Regular adjusts itself to stay legible and picks up colour. Clear shows more of what is behind it, so its label is harder to read. Tint colours the glass. Identity draws no glass; only the label remains. Only the circle with interactive glass reacts to a press.") {
            Stage(.plain, "regular · clear · regular tinted · identity", backdrop: .drifting, height: 150) {
                HStack(spacing: 12) {
                    pill("Regular", .regular)
                    pill("Clear", .clear)
                    pill("Tinted", .regular.tint(.orange))
                    pill("Identity", .identity)
                }
            }
            Stage(.plain, "hand outline: .regular  ·  filled hand: .regular.interactive()", height: 150) {
                HStack(spacing: 40) {
                    Button {} label: { IconLabel(title: "Plain", systemImage: "hand.tap") }
                        .buttonStyle(.plain).glassEffect(.regular, in: .circle)
                    Button {} label: { IconLabel(title: "Interactive", systemImage: "hand.tap.fill") }
                        .buttonStyle(.plain).glassEffect(.regular.interactive(), in: .circle)
                }
            }
            Stage(.plain, "the same regular glass, small and large. Apple: larger glass is more opaque and avoids flipping between light and dark. There is no thickness setting; size does it.", backdrop: .drifting, height: 220) {
                HStack(spacing: 24) {
                    Image(systemName: "drop").frame(width: 44, height: 44).glassEffect(.regular, in: .circle)
                    Text("Large surface").font(.headline).frame(width: 220, height: 150)
                        .glassEffect(.regular, in: .rect(cornerRadius: 28))
                }
            }
        }
    }

    private func pill(_ title: LocalizedStringKey, _ glass: Glass) -> some View {
        Text(title).font(.subheadline.weight(.semibold)).padding(.horizontal, 12).padding(.vertical, 10)
            .glassEffect(glass)
    }
}

// MARK: Custom controls

struct ControlsDemo: View {
    enum Mode: String, CaseIterable, Identifiable {
        case move = "Move", rotate = "Rotate", scale = "Scale"
        var id: Self { self }
    }
    @State private var mode = Mode.move
    @State private var amount = 0.4
    @State private var applied = 0
    @Namespace private var selection
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        DemoScroll(action: "Tap the segments in all three pickers. Drag the slider.",
                   look: "Both sit on ordinary content, where a picker lives. Under Don\u{2019}t, every segment has its own glass on top of the bar\u{2019}s glass. Under Do, the system segmented picker brings its own glass behaviour. The third stage is the technique for a control the system does not have: one glass surface, and the selection is a fill inside it.") {
            Compare {
                Stage(.dont, "glass on every segment, on a glass bar", backdrop: .content) {
                    HStack(spacing: 4) {
                        ForEach(Mode.allCases) { item in
                            Button { mode = item } label: {
                                Text(item.rawValue).padding(.horizontal, 14).frame(minHeight: 44).contentShape(.capsule)
                            }
                            .buttonStyle(.plain)
                            .glassEffect(mode == item ? .regular.tint(.accentColor) : .regular)
                            .accessibilityAddTraits(mode == item ? .isSelected : [])
                        }
                    }
                    .padding(4)
                    .glassEffect()
                }
                Stage(.good, "the system control: Picker with .pickerStyle(.segmented)", backdrop: .content) {
                    Picker("Mode", selection: $mode) {
                        ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented).labelsHidden().frame(maxWidth: 280)
                }
            }
            Stage(.plain, "only when no system control fits: one glass surface, selection as a fill inside it") {
                HStack(spacing: 4) {
                    ForEach(Mode.allCases) { item in
                        Button { withAnimation(reduceMotion ? nil : .snappy) { mode = item } } label: {
                            Text(item.rawValue).padding(.horizontal, 14).frame(minHeight: 44)
                                .background {
                                    if mode == item {
                                        Capsule().fill(.tint.opacity(0.3))
                                            .matchedGeometryEffect(id: "selection", in: selection)
                                    }
                                }
                                .contentShape(.capsule)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(mode == item ? .isSelected : [])
                    }
                }
                .padding(4)
                .glassEffect(.regular.interactive(), in: .capsule)
            }
            Stage(.plain, "system styles: .glass · .glassProminent (one primary action per view)", height: 130) {
                GlassEffectContainer(spacing: 12) {
                    HStack(spacing: 12) {
                        Button("Cancel") { applied = 0 }.buttonStyle(.glass)
                        Button("Apply \(applied)") { applied += 1 }.buttonStyle(.glassProminent)
                    }
                    .controlSize(.large)
                }
            }
            Stage(.plain, "the system slider, with no glass added: watch its thumb while you drag", height: 130) {
                Slider(value: $amount) { Text("Amount") }.frame(maxWidth: 260)
            }
        }
    }
}

// MARK: Layering mistakes

struct LayeringDemo: View {
    var body: some View {
        DemoScroll(action: "In the first pair, compare where the glass is. In the others, watch the content slide under each control (it stands still with Reduce Motion).",
                   look: "Liquid Glass bends the content at its edges, picks up its colour and can switch its label between dark and light. Each caption names what its Don\u{2019}t is missing.") {
            pair("Glass belongs to the layer that floats, not to the content")
            Compare {
                Stage(.dont, "glass on every row, in a container around the list: the picture shows through every row and the floating bar no longer stands out", backdrop: .window, height: 360) {
                    MiniScreen(glassRows: true)
                }
                Stage(.good, "rows are opaque content; only the bar that floats above them is glass", backdrop: .window, height: 360) {
                    MiniScreen(glassRows: false)
                }
            }
            pair("An imitation is not glass")
            Compare {
                Stage(.dont, "black at 50% opacity: no bending at the edge, a fixed white label, and its outline vanishes over dark content", backdrop: .drifting) {
                    control.foregroundStyle(.white).background(.black.opacity(0.5), in: .capsule)
                }
                Stage(.dont, "a material: it blurs the content, but has no bending edge and none of the glass\u{2019}s light and dark switching", backdrop: .drifting) {
                    control.background(.ultraThinMaterial, in: .capsule)
                }
                Stage(.good, "glassEffect(): bends the content at its edge and adjusts itself and its label", backdrop: .drifting) {
                    control.glassEffect()
                }
            }
            pair("One layer of glass")
            Compare {
                Stage(.dont, "a material under the glass: the glass now sits on the plate, not on the content", backdrop: .drifting) {
                    control.glassEffect().padding(10).background(.regularMaterial, in: .capsule)
                }
                Stage(.dont, "a glass button on a glass panel: glass on glass", backdrop: .drifting) {
                    panel { Button("Cancel") {}.buttonStyle(.glass) }
                }
                Stage(.good, "an ordinary bordered button inside the one glass panel", backdrop: .drifting) {
                    panel { Button("Cancel") {}.buttonStyle(.bordered) }
                }
            }
            pair("Colour means one thing")
            Compare {
                Stage(.dont, "every control tinted: nothing is primary (a diagram, not working buttons)", backdrop: .drifting) {
                    bar(tints: [.red, .orange, .green, .blue])
                }
                Stage(.good, "tint only the primary action; the rest carry no colour", backdrop: .drifting) {
                    bar(tints: [nil, nil, nil, .blue])
                }
            }
        }
    }

    private func pair(_ title: LocalizedStringKey) -> some View {
        Text(title).font(.headline).padding(.top, 8)
    }

    private var control: some View {
        Label("Snap to grid", systemImage: "scope").font(.title3.weight(.medium))
            .padding(.horizontal, 22).padding(.vertical, 16)
    }

    private func panel(@ViewBuilder button: () -> some View) -> some View {
        VStack(spacing: 12) {
            Text("Export").font(.headline)
            button().controlSize(.large)
        }
        .padding(22)
        .glassEffect(.regular, in: .rect(cornerRadius: 28))
        .allowsHitTesting(false)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Diagram: a glass panel titled Export with a Cancel button")
    }

    private func bar(tints: [Color?]) -> some View {
        let symbols = ["trash", "square.and.arrow.up", "heart", "checkmark"]
        let tinted = tints.compactMap { $0 }.count
        return GlassEffectContainer(spacing: 12) {
            HStack(spacing: 12) {
                ForEach(Array(zip(symbols, tints)), id: \.0) { symbol, tint in
                    Image(systemName: symbol).font(.title3).frame(width: 52, height: 52)
                        .glassEffect(.regular.tint(tint), in: .circle)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(tinted == 1 ? "Four glass controls; only the confirm control is tinted" : "Four glass controls, each tinted a different colour")
    }
}

/// A small screen: a list of documents with a floating bar. The only difference is where the glass is.
private struct MiniScreen: View {
    let glassRows: Bool
    private static let colors: [Color] = [.pink, .orange, .green, .blue, .purple]

    var body: some View {
        ZStack(alignment: .bottom) {
            if glassRows {
                GlassEffectContainer { rows }
            } else {
                rows
            }
            HStack(spacing: 28) {
                ForEach(["square.grid.2x2", "magnifyingglass", "plus"], id: \.self) { Image(systemName: $0) }
            }
            .font(.title3).padding(.horizontal, 26).padding(.vertical, 14)
            .glassEffect()
            .padding(.bottom, 10)
        }
        .frame(maxWidth: 320)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(glassRows ? "Five document rows, each with glass, and a glass bar" : "Five opaque document rows under one glass bar")
    }

    private var rows: some View {
        VStack(spacing: 8) {
            ForEach(0..<5, id: \.self) { index in
                HStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 8).fill(Self.colors[index]).frame(width: 40, height: 40)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: "Document \(index + 1)").font(.subheadline.weight(.semibold))
                        Text(verbatim: "Edited today").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(10)
                .modifier(RowSurface(isGlass: glassRows))
            }
        }
    }

    private struct RowSurface: ViewModifier {
        let isGlass: Bool
        func body(content: Content) -> some View {
            if isGlass {
                content.glassEffect(.regular, in: .rect(cornerRadius: 14))
            } else {
                content.background(.background, in: .rect(cornerRadius: 14))
            }
        }
    }
}

// MARK: Concentric shapes

struct ConcentricDemo: View {
    @State private var inset = 12.0

    var body: some View {
        DemoScroll(action: "Drag Padding from 4 to 28.",
                   look: "The panel\u{2019}s radius is 36. Under Don\u{2019}t, the fixed 8 pt radius only fits at padding 28 (36 − 28 = 8) and is too tight everywhere else. Under Do, the button\u{2019}s radius follows the padding.") {
            Compare {
                Stage(.dont, "fixed radius: .rect(cornerRadius: 8)", height: 210) { card(AnyShape(.rect(cornerRadius: 8))) }
                Stage(.good, "ConcentricRectangle inside .containerShape", height: 210) {
                    card(AnyShape(ConcentricRectangle(corners: .concentric(minimum: 4), isUniform: true)))
                }
            }
            OptionsCard {
                Slider(value: $inset, in: 4...28) { Text("Padding") }
                Text("Padding: \(inset, format: .number.precision(.fractionLength(0))) pt").font(.footnote).foregroundStyle(.secondary)
            }
        }
    }

    private func card(_ shape: AnyShape) -> some View {
        VStack(spacing: inset) {
            Text("Export").font(.headline)
            Button {} label: {
                Text("Continue").frame(maxWidth: .infinity).padding(.vertical, 14)
                    .foregroundStyle(.white)
                    .background(.tint, in: shape)
                    .contentShape(shape)
            }
            .buttonStyle(.plain)
        }
        .padding(inset)
        .frame(width: 240)
        .glassEffect(.regular, in: .rect(cornerRadius: 36))
        .containerShape(.rect(cornerRadius: 36))
        .allowsHitTesting(false)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Diagram: a glass panel titled Export with a Continue button")
    }
}

// MARK: Clear glass over media

struct ClearOverMediaDemo: View {
    var body: some View {
        DemoScroll(action: "Compare the three players.",
                   look: "Clear glass with no dimming loses its white symbols on bright media. Apple suggests a 35% dark layer under clear glass on bright content; here it brings the symbols back. Regular glass (with primary-coloured symbols) needs no dimming but covers more of the picture. System players already dim for you.") {
            Compare {
                Stage(.dont, "clear glass straight on bright media", backdrop: .media) { transport(.clear) }
                Stage(.good, "clear glass over a 35% dimming layer", backdrop: .media) {
                    ZStack {
                        Color.black.opacity(0.35).padding(-12)
                        transport(.clear)
                    }
                }
                Stage(.plain, "regular glass, no dimming", backdrop: .media) { transport(.regular) }
            }
        }
    }

    private func transport(_ glass: Glass) -> some View {
        GlassEffectContainer(spacing: 14) {
            HStack(spacing: 14) {
                ForEach(["backward.fill", "play.fill", "forward.fill"], id: \.self) { name in
                    Image(systemName: name).font(.title3.bold()).frame(width: 50, height: 50)
                        .foregroundStyle(glass == .clear ? AnyShapeStyle(.white) : AnyShapeStyle(.primary))
                        .glassEffect(glass, in: .circle)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Back, play and forward symbols on glass circles")
    }
}

// MARK: Accessibility settings

struct AccessibilityDemo: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var contrast

    #if os(macOS)
    private static let settingsPath: LocalizedStringKey = "In System Settings › Accessibility › Display, switch on Reduce Transparency, then Increase Contrast, and come back each time."
    #else
    private static let settingsPath: LocalizedStringKey = "In Settings › Accessibility › Display & Text Size, switch on Reduce Transparency, then Increase Contrast, and come back each time."
    #endif

    var body: some View {
        DemoScroll(action: Self.settingsPath,
                   look: "The glass changes by itself: more frosted with Reduce Transparency, a contrasting border with Increase Contrast. No code here asks for that. The upper label uses secondary text: in each setting, check that it is still readable as the content slides under it.") {
            Stage(.plain, "upper label: secondary text on glass · lower label: primary text on glass", backdrop: .drifting, height: 190) {
                VStack(spacing: 16) {
                    Label("Rendering", systemImage: "hourglass").foregroundStyle(.secondary)
                        .padding(.horizontal, 14).padding(.vertical, 10).glassEffect()
                    Label("Rendering", systemImage: "hourglass")
                        .padding(.horizontal, 14).padding(.vertical, 10).glassEffect()
                }
            }
            OptionsCard {
                LabeledContent("Reduce Motion", value: reduceMotion ? "On" : "Off")
                LabeledContent("Reduce Transparency", value: reduceTransparency ? "On" : "Off")
                LabeledContent("Increase Contrast", value: contrast == .increased ? "On" : "Off")
            }
        }
    }
}
