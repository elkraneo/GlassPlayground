// UIKit: two glass elements in a glass container; show and hide by setting the effect inside an
// animation (not by fading the view); a new effect object to change tint.
import UIKit

final class FloatingControls: UIView {
    private let container = UIVisualEffectView()
    private let snap = UIVisualEffectView()
    private let snapButton = UIButton(configuration: .plain())
    private let apply = UIButton(configuration: .prominentGlass())
    private var isSnapVisible = true
    private var tint: UIColor?

    init(snapAction: UIAction, applyAction: UIAction) {
        super.init(frame: .zero)
        let containerEffect = UIGlassContainerEffect()
        containerEffect.spacing = 20
        container.effect = containerEffect
        addSubview(container)

        snapButton.configuration?.image = UIImage(systemName: "scope")
        snapButton.accessibilityLabel = "Snap"
        snapButton.addAction(snapAction, for: .primaryActionTriggered)
        snap.contentView.addSubview(snapButton)             // content goes in the glass's contentView
        snap.cornerConfiguration = .capsule()
        container.contentView.addSubview(snap)              // glass goes in the container's contentView

        apply.configuration?.title = "Apply"
        apply.addAction(applyAction, for: .primaryActionTriggered)
        container.contentView.addSubview(apply)
        updateEffect(animated: false)
    }

    @available(*, unavailable) required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override var intrinsicContentSize: CGSize { CGSize(width: 180, height: 48) }

    override func layoutSubviews() {
        super.layoutSubviews()
        container.frame = bounds
        snap.frame = CGRect(x: 0, y: 0, width: 48, height: bounds.height)
        snapButton.frame = snap.bounds
        apply.frame = CGRect(x: 60, y: 0, width: bounds.width - 60, height: bounds.height)
    }

    func setSnapVisible(_ visible: Bool) { isSnapVisible = visible; updateEffect(animated: true) }
    func setTint(_ color: UIColor?) { tint = color; updateEffect(animated: true) }

    private func updateEffect(animated: Bool) {
        var effect: UIGlassEffect?
        if isSnapVisible {
            let glass = UIGlassEffect(style: .regular)      // a new effect each time, also for a new tint
            glass.tintColor = tint
            glass.isInteractive = true
            effect = glass
        }
        let change = {
            self.snap.effect = effect                       // the glass materializes or dematerializes
            self.snapButton.alpha = self.isSnapVisible ? 1 : 0   // only the content fades
        }
        if animated { UIView.animate(withDuration: 0.3, animations: change) } else { change() }
        snap.isUserInteractionEnabled = isSnapVisible
    }
}

// Bars: a prominent Done, a status item without the shared glass background.
func configureBarItems(_ viewController: UIViewController) {
    let done = UIBarButtonItem(systemItem: .done)
    done.style = .prominent
    let status = UIBarButtonItem(customView: UIImageView(image: UIImage(systemName: "checkmark.icloud")))
    status.hidesSharedBackground = true
    viewController.navigationItem.rightBarButtonItems = [done, .fixedSpace(0), status]
}

// A view of yours that floats over the bottom of a scroll view takes part in its edge effect.
func joinBottomEdgeEffect(of scrollView: UIScrollView, overlay: UIView) {
    let interaction = UIScrollEdgeElementContainerInteraction()
    interaction.scrollView = scrollView
    interaction.edge = .bottom
    overlay.addInteraction(interaction)
}
