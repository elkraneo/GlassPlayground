import SwiftUI

/// A screen: what to do, what to look for, then labelled stages and plain options in the content layer.
struct DemoScroll<Content: View>: View {
    let action: LocalizedStringKey
    let look: LocalizedStringKey
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Brief(action: action, look: look)
                content
            }
            .padding()
            .frame(maxWidth: 900, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
    }
}

/// What to do (hand) and what to look for (eye).
struct Brief: View {
    let action: LocalizedStringKey
    let look: LocalizedStringKey
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(action, systemImage: "hand.tap")
            Label(look, systemImage: "eye")
        }
        .font(.callout)
    }
}

struct VerdictCaption: View {
    let verdict: Verdict
    let caption: LocalizedStringKey
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Image(systemName: verdict.symbol).foregroundStyle(verdict.color)
            verdict == .plain ? Text(caption) : Text("\(Text(verdict.prefix).bold()): \(Text(caption))")
        }
        .font(.footnote)
    }
}

enum Verdict {
    case dont, good, plain
    var symbol: String {
        switch self {
        case .dont: "xmark.circle.fill"
        case .good: "checkmark.circle.fill"
        case .plain: "circle.dotted"
        }
    }
    var color: Color {
        switch self {
        case .dont: .red
        case .good: .green
        case .plain: .secondary
        }
    }
    var prefix: LocalizedStringKey {
        switch self {
        case .dont: "Don't"
        case .good: "Do"
        case .plain: ""
        }
    }
}

/// A specimen area with the same backdrop every time, so two stages can be compared.
struct Stage<Content: View>: View {
    enum Backdrop { case split, drifting, media, window, content }
    let verdict: Verdict
    let caption: LocalizedStringKey
    var backdrop = Backdrop.split
    var height: CGFloat = 190
    @ViewBuilder var content: Content

    init(_ verdict: Verdict, _ caption: LocalizedStringKey, backdrop: Backdrop = .split, height: CGFloat = 190,
         @ViewBuilder content: () -> Content) {
        self.verdict = verdict; self.caption = caption; self.backdrop = backdrop; self.height = height
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                switch backdrop {
                case .split: SplitBackdrop()
                case .drifting: DriftingBackdrop()
                case .window: WindowBackdrop()
                case .content: Rectangle().fill(.background.secondary)
                case .media: MediaBackdrop()
                }
                content.padding(12)
            }
            .frame(maxWidth: .infinity, minHeight: height)
            .clipShape(.rect(cornerRadius: 20))
            VerdictCaption(verdict: verdict, caption: caption)
        }
        // A fixed ideal width, so Compare decides by the specimens and not by the length of a caption.
        .frame(idealWidth: 280)
    }
}

/// Light text content on the left, dark on the right, and a colour band: glass over it shows how it adapts.
struct SplitBackdrop: View {
    var body: some View {
        ZStack {
            HStack(spacing: 0) {
                side(background: Color(white: 0.96), text: .black)
                side(background: Color(white: 0.08), text: .white)
            }
            LinearGradient(colors: [.pink, .orange, .yellow, .green, .blue, .purple], startPoint: .leading, endPoint: .trailing)
                .frame(height: 22)
                .rotationEffect(.degrees(-6))
                .offset(y: 58)
        }
        .accessibilityHidden(true)
    }

    private func side(background: Color, text: Color) -> some View {
        background.overlay {
            VStack(spacing: 5) {
                ForEach(0..<12, id: \.self) { _ in
                    Text(verbatim: "Liquid Glass bends and blurs the content behind it. 0123456789")
                        .font(.caption2).lineLimit(1).fixedSize()
                }
            }
            .foregroundStyle(text)
        }
        .clipped()
    }
}

/// The split backdrop sliding from side to side under the specimen: real glass follows it, an imitation does not.
/// Stands still with Reduce Motion.
struct DriftingBackdrop: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShifted = false

    var body: some View {
        // An overlay, so the wide backdrop never widens the page.
        Color.clear.overlay {
            SplitBackdrop()
                .frame(width: 1400)
                .offset(x: reduceMotion ? 0 : (isShifted ? 170 : -170))
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) { isShifted = true }
        }
    }
}

/// An app window with a picture as its background, so glass in the content layer has something to pick up.
struct WindowBackdrop: View {
    var body: some View {
        LinearGradient(colors: [.indigo, .teal, .mint], startPoint: .topLeading, endPoint: .bottomTrailing)
            .overlay(alignment: .topTrailing) { Circle().fill(.yellow).frame(width: 140, height: 140).offset(x: 30, y: -30) }
            .overlay(alignment: .bottomLeading) { Circle().fill(.pink).frame(width: 180, height: 180).offset(x: -50, y: 50) }
            .accessibilityHidden(true)
    }
}

struct MediaBackdrop: View {
    var body: some View {
        LinearGradient(colors: [.yellow, .white, .cyan], startPoint: .top, endPoint: .bottom)
            .overlay { Image(systemName: "sun.max.fill").font(.system(size: 150)).foregroundStyle(.white) }
            .accessibilityHidden(true)
    }
}

/// Two or three stages: side by side when they fit, stacked when they do not (iPhone, a narrow window).
struct Compare<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 16) { content }
            VStack(alignment: .leading, spacing: 16) { content }
        }
    }
}

/// Options live in the content layer as ordinary controls.
struct OptionsCard<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 12) { content }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.fill.tertiary, in: .rect(cornerRadius: 16))
    }
}

/// The label of a plain button that carries its own glass: the whole 48 pt shape is the target.
struct IconLabel: View {
    let title: LocalizedStringKey
    let systemImage: String
    var body: some View {
        Label(title, systemImage: systemImage)
            .labelStyle(.iconOnly).font(.title3)
            .frame(width: 48, height: 48)
            .contentShape(.rect)
    }
}

enum Pace {
    /// Slow motion makes a morph readable; Reduce Motion keeps an animation without the bounce.
    static func animation(isSlow: Bool, reduceMotion: Bool) -> Animation {
        if Autoplay.isOn { return .linear(duration: 2.5) }
        // Reduce Motion wins over Slow motion: a short plain animation, so the glass still transitions.
        if reduceMotion { return .default }
        return isSlow ? .linear(duration: 2.5) : .bouncy
    }
}

enum Autoplay {
    static let isOn = UserDefaults.standard.bool(forKey: "autoplay")
    /// Calls `toggle` every few seconds while the screen is visible (`-autoplay YES`, for review captures).
    static func run(_ toggle: @MainActor () -> Void) async {
        guard isOn else { return }
        while true {
            do { try await Task.sleep(for: .seconds(2)) } catch { return }
            await toggle()
            do { try await Task.sleep(for: .seconds(4)) } catch { return }
        }
    }
}
