// AppKit: content inside the glass (contentView), siblings grouped in a container, interactive on 27.
import AppKit

func makeFloatingPalette(symbols: [(name: String, title: String)], target: AnyObject?, action: Selector?) -> NSView {
    let container = NSGlassEffectContainerView()
    container.spacing = 12
    let stack = NSStackView()
    stack.spacing = 8
    for symbol in symbols {
        guard let image = NSImage(systemSymbolName: symbol.name, accessibilityDescription: symbol.title) else { continue }
        let button = NSButton(image: image, target: target, action: action)
        button.isBordered = false             // plain content: no bezel or second glass inside the glass
        let glass = NSGlassEffectView()
        glass.contentView = button            // what shows inside the glass is its contentView
        glass.cornerRadius = 18
        glass.style = .regular
        if #available(macOS 27.0, *) { glass.effectIsInteractive = true }
        glass.widthAnchor.constraint(equalToConstant: 36).isActive = true
        glass.heightAnchor.constraint(equalToConstant: 36).isActive = true
        stack.addArrangedSubview(glass)
    }
    container.contentView = stack
    return container
}

// A toolbar item as the primary action of its toolbar.
func makeProminent(_ item: NSToolbarItem) {
    item.style = .prominent
}

// A standalone glass button outside a toolbar.
func makeGlassButton(title: String, target: AnyObject?, action: Selector?) -> NSButton {
    let button = NSButton(title: title, target: target, action: action)
    button.bezelStyle = .glass
    button.borderShape = .capsule
    button.controlSize = .extraLarge
    return button
}
