import SwiftUI

enum Demo: String, CaseIterable, Identifiable {
    case morph, spacing, union, variants, controls, concentric
    case toolbar, presentations, bars, backgroundExtension, tabBar
    case layering, clearOverMedia, accessibility
    case uikit, appkit

    var id: Self { self }

    enum Section: String, CaseIterable, Identifiable {
        case material, system, care, frameworks
        var id: Self { self }
        var title: LocalizedStringKey {
            switch self {
            case .material: "Custom glass"
            case .system: "System components"
            case .care: "Legibility and mistakes"
            case .frameworks: "UIKit and AppKit"
            }
        }
        var demos: [Demo] { Demo.allCases.filter { $0.section == self && $0.isAvailable } }
    }

    var section: Section {
        switch self {
        case .morph, .spacing, .union, .variants, .controls, .concentric: .material
        case .toolbar, .presentations, .bars, .backgroundExtension, .tabBar: .system
        case .layering, .clearOverMedia, .accessibility: .care
        case .uikit, .appkit: .frameworks
        }
    }

    var isAvailable: Bool {
        switch self {
        #if os(macOS)
        case .uikit, .tabBar: false
        #else
        case .appkit: false
        #endif
        default: true
        }
    }

    var title: LocalizedStringKey {
        switch self {
        case .variants: "Variants and size"
        case .morph: "Morphing"
        case .spacing: "Merging and spacing"
        case .union: "Union"
        case .controls: "Custom controls"
        case .concentric: "Concentric shapes"
        case .toolbar: "Toolbar grouping"
        case .presentations: "Presentations from their source"
        case .bars: "Custom bars and scroll edges"
        case .backgroundExtension: "Background extension"
        case .tabBar: "Tab bar and accessory"
        case .clearOverMedia: "Clear glass over media"
        case .accessibility: "Accessibility settings"
        case .layering: "Layering mistakes"
        case .uikit: "UIKit glass"
        case .appkit: "AppKit glass"
        }
    }

    var symbol: String {
        switch self {
        case .variants: "circle.lefthalf.filled"
        case .morph: "circle.grid.cross"
        case .spacing: "circle.hexagongrid"
        case .union: "rectangle.on.rectangle"
        case .controls: "switch.2"
        case .concentric: "square.on.square.dashed"
        case .toolbar: "menubar.rectangle"
        case .presentations: "rectangle.bottomhalf.inset.filled"
        case .bars: "rectangle.topthird.inset.filled"
        case .backgroundExtension: "sidebar.left"
        case .tabBar: "dock.rectangle"
        case .clearOverMedia: "play.rectangle"
        case .accessibility: "accessibility"
        case .layering: "exclamationmark.triangle"
        case .uikit: "iphone"
        case .appkit: "macwindow"
        }
    }

    @MainActor @ViewBuilder var destination: some View {
        switch self {
        case .variants: VariantsDemo()
        case .morph: MorphDemo()
        case .spacing: SpacingDemo()
        case .union: UnionDemo()
        case .controls: ControlsDemo()
        case .concentric: ConcentricDemo()
        case .toolbar: ToolbarDemo()
        case .presentations: PresentationsDemo()
        case .bars: BarsDemo()
        case .backgroundExtension: BackgroundExtensionDemo()
        case .clearOverMedia: ClearOverMediaDemo()
        case .accessibility: AccessibilityDemo()
        case .layering: LayeringDemo()
        #if os(iOS)
        case .tabBar: TabBarDemo()
        case .uikit: UIKitGlassDemo()
        case .appkit: EmptyView()
        #else
        case .appkit: AppKitGlassDemo()
        case .tabBar, .uikit: EmptyView()
        #endif
        }
    }
}
