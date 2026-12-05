import SwiftUI

#if os(iOS)
import UIKit

struct UIKitGlassDemo: View {
    @State private var isSpread = false
    @State private var isTinted = false
    @State private var isVisible = true
    @State private var mutatesInPlace = false

    var body: some View {
        DemoScroll(action: "Flip Spread apart on and off, then Visible, then Tinted.",
                   look: "The two shapes are one fused shape when close (gap 4, container spacing 24) and pull apart like drops. Hiding removes the glass by setting effect to nil inside the animation, never by fading the glass view; only the symbols inside fade. Tint is applied by assigning a new effect. Keep Visible on and switch Mutate tint in place on to probe whether changing tintColor on the installed effect also redraws.") {
            Stage(.plain, "UIVisualEffectView + UIGlassEffect inside a UIGlassContainerEffect (spacing 24)") {
                UIKitGlassView(isSpread: isSpread, isTinted: isTinted, isVisible: isVisible, mutatesInPlace: mutatesInPlace)
                    .frame(height: 80)
            }
            OptionsCard {
                Toggle("Spread apart", isOn: $isSpread)
                Toggle("Visible", isOn: $isVisible)
                Toggle("Tinted", isOn: $isTinted)
                Toggle("Mutate tint in place (instead of a new effect)", isOn: $mutatesInPlace)
            }
        }
    }
}

private struct UIKitGlassView: UIViewRepresentable {
    let isSpread: Bool
    let isTinted: Bool
    let isVisible: Bool
    let mutatesInPlace: Bool

    func makeUIView(context: Context) -> GlassPairView { GlassPairView() }
    func updateUIView(_ view: GlassPairView, context: Context) {
        view.update(isSpread: isSpread, isTinted: isTinted, isVisible: isVisible, mutatesInPlace: mutatesInPlace)
    }
}

final class GlassPairView: UIView {
    private let container = UIVisualEffectView()
    private let leading = UIVisualEffectView()
    private let trailing = UIVisualEffectView()
    private var isSpread = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        let effect = UIGlassContainerEffect()
        effect.spacing = 24
        container.effect = effect
        addSubview(container)
        for (view, symbol) in [(leading, "scope"), (trailing, "ruler")] {
            let image = UIImageView(image: UIImage(systemName: symbol))
            image.tintColor = .label
            image.contentMode = .center
            image.frame = CGRect(x: 0, y: 0, width: 56, height: 56)
            view.contentView.addSubview(image)                 // content inside the glass
            view.cornerConfiguration = .capsule()
            view.effect = Self.glass(tinted: false)
            container.contentView.addSubview(view)             // glass inside the container
        }
    }

    @available(*, unavailable) required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    private static func glass(tinted: Bool) -> UIGlassEffect {
        let glass = UIGlassEffect(style: .regular)
        glass.isInteractive = true
        glass.tintColor = tinted ? .systemOrange : nil
        return glass
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        container.frame = bounds
        let gap: CGFloat = isSpread ? 60 : 4
        let y = (bounds.height - 56) / 2
        leading.frame = CGRect(x: bounds.midX - 56 - gap / 2, y: y, width: 56, height: 56)
        trailing.frame = CGRect(x: bounds.midX + gap / 2, y: y, width: 56, height: 56)
    }

    func update(isSpread: Bool, isTinted: Bool, isVisible: Bool, mutatesInPlace: Bool) {
        self.isSpread = isSpread
        setNeedsLayout()
        if mutatesInPlace, isVisible, let a = leading.effect as? UIGlassEffect, let b = trailing.effect as? UIGlassEffect {
            // The probe: change the tint of the effect objects already assigned, without reassigning.
            a.tintColor = isTinted ? .systemOrange : nil
            b.tintColor = isTinted ? .systemOrange : nil
            UIView.animate(springDuration: 0.4) { self.layoutIfNeeded() }
            return
        }
        let reduceMotion = UIAccessibility.isReduceMotionEnabled
        UIView.animate(springDuration: reduceMotion ? 0.2 : 0.5, bounce: reduceMotion ? 0 : 0.3) {
            let effect = isVisible ? Self.glass(tinted: isTinted) : nil
            self.leading.effect = effect
            self.trailing.effect = effect
            self.leading.contentView.alpha = isVisible ? 1 : 0
            self.trailing.contentView.alpha = isVisible ? 1 : 0
            self.layoutIfNeeded()
        }
    }
}
#endif

#if os(macOS)
import AppKit

struct AppKitGlassDemo: View {
    @State private var isTinted = false

    var body: some View {
        DemoScroll(action: "Press the three circles, then flip Tinted.",
                   look: "Each circle is an NSGlassEffectView with its button as contentView, grouped in one NSGlassEffectContainerView. On macOS 27 they react to the press (effectIsInteractive).") {
            Stage(.plain, "NSGlassEffectView × 3 in an NSGlassEffectContainerView") {
                AppKitGlassView(isTinted: isTinted).frame(width: 200, height: 64)
            }
            OptionsCard { Toggle("Tinted", isOn: $isTinted) }
        }
    }
}

private struct AppKitGlassView: NSViewRepresentable {
    let isTinted: Bool

    func makeNSView(context: Context) -> NSGlassEffectContainerView {
        let container = NSGlassEffectContainerView()
        container.spacing = 12
        let stack = NSStackView()
        stack.spacing = 8
        for (symbol, name) in [("scope", "Snap"), ("ruler", "Measure"), ("angle", "Angle")] {
            let button = NSButton(image: NSImage(systemSymbolName: symbol, accessibilityDescription: name)!, target: nil, action: nil)
            button.isBordered = false
            let glass = NSGlassEffectView()
            glass.contentView = button
            glass.cornerRadius = 22
            glass.effectIsInteractive = true
            glass.widthAnchor.constraint(equalToConstant: 44).isActive = true
            glass.heightAnchor.constraint(equalToConstant: 44).isActive = true
            stack.addArrangedSubview(glass)
        }
        container.contentView = stack
        return container
    }

    func updateNSView(_ container: NSGlassEffectContainerView, context: Context) {
        guard let stack = container.contentView as? NSStackView else { return }
        for case let glass as NSGlassEffectView in stack.arrangedSubviews {
            glass.tintColor = isTinted ? .systemOrange : nil
        }
    }
}
#endif
