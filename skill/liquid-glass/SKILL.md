---
name: liquid-glass
description: Use when adopting, writing or reviewing Apple's Liquid Glass in SwiftUI, UIKit or AppKit on the OS 26 and 27 SDKs (iOS, iPadOS, Mac Catalyst, macOS, tvOS, watchOS) — glassEffect, GlassEffectContainer, glassEffectID, glassEffectUnion, glass button styles, UIGlassEffect, NSGlassEffectView, moving bars and sheets to the new design — when designing, redesigning or reviewing a bar, tab view, toolbar, sheet, inspector, sidebar or a custom row of controls (chips, pills, a floating button cluster) for those OS versions, even if nobody says "glass" — or when asked to "add Liquid Glass", make a control "glassy", or fix glass that does not morph, merge or stay legible.
---

# Liquid Glass

Three kinds of statement appear here; they are marked where it matters.

- **SDK**: names and availability, from the Xcode 27.2 SDKs. `check.sh` typechecks every file in `examples/` (iOS and macOS at 26.0 and 27.0; the custom-glass examples also on tvOS and watchOS, compiles the names cited in prose (`examples/12_names_in_prose_ios.swift`), and confirms that every entry of the wrong-names table in section 11 is rejected.
- **Apple**: guidance from WWDC25 sessions 219 (Meet Liquid Glass), 356 (design system), 323 / 284 / 310 (SwiftUI / UIKit / AppKit), the articles "Adopting Liquid Glass" and "Applying Liquid Glass to custom views", and the Human Interface Guidelines.
- **Observed**: what was seen in the companion app, Glass Playground (https://github.com/elkraneo/GlassPlayground), on macOS 27.2 and an iPhone on iOS 27. Observations are not rules.

The two failures this skill exists to stop: **glass on everything** (a material or `glassEffect` on every row, card and panel) and **glass that never moves** (controls that pop or fade in where they should grow out of their neighbours).

## 0. Facts

1. SDK: the appearance controls of `Glass` are `.regular` and `.clear`, plus `.tint(Color?)` and `.interactive(Bool)`; `.identity` means no effect. **There is no thickness, frost, blur or depth setting on glass.** Apple: larger glass surfaces look thicker by themselves; you get that from the right component (menu, sheet, sidebar), not from a parameter.
2. A user setting chooses between clearer and more tinted glass (a Clear/Tinted choice since 26.1, a slider in 27, when the look was also retuned). No public API for reading it was found in SwiftUI, UIKit or AppKit 27.2: design for both ends.
3. SDK: no `Glass` variant or modifier was added in 27. 27 added, among others, bar APIs, AppKit's `effectIsInteractive` and more concentric-corner API.
4. Platforms: the glass APIs (`Glass`, `glassEffect`, `GlassEffectContainer`, the glass button styles) exist on iOS, iPadOS, Mac Catalyst, macOS, tvOS and watchOS 26+. **They do not exist on visionOS**, which keeps `glassBackgroundEffect` (and that does not exist elsewhere). Other APIs named here vary by platform: section 8 lists the exceptions.
5. Deployment target: if the app still supports OS 25 or earlier, gate every API here with `if #available(iOS 26, *)` and keep a native fallback.
6. Apps built with the 27 SDK get the new design; the compatibility key `UIDesignRequiresCompatibility` no longer opts out (iOS, iPadOS, macOS, Catalyst, tvOS).

## 1. Order of work

1. **System components first.** Bars, tab views, sheets, menus, popovers, alerts, sidebars and inspectors take the new design by themselves. Look for overrides that interfere with it (custom bar backgrounds, `toolbarBackground`, `presentationBackground`, `UIBarAppearance` colours, an `NSVisualEffectView` behind a sidebar) and remove the ones that do.
2. **Then the bar APIs:** grouping, spacers, prominence, badges, scroll edge effects, search placement, tab accessory. These are options, not a checklist.
3. **Custom glass last, and little of it:** a few floating controls the system has no component for.

"Add Liquid Glass" usually means step 1 or 2. Reaching for `glassEffect` first is the mistake.

### Which component for the structure

Decide this before any glass: the system draws each of these as glass for you, and the wrong one stays wrong however it is styled. Apple (HIG pages Tab bars, Toolbars, Segmented controls, Tab views, Sheets):

| People need to | Use | Apple's words |
|---|---|---|
| Move between top-level sections of the app | a tab bar (`TabView`, `examples/13_tab_bar_ios.swift`) | "Use a tab bar to support navigation, not to provide actions." |
| Act on what is in the current view | toolbar items | "If you need to provide controls that act on elements in the current view, use a toolbar instead." |
| Switch between closely related views of one thing (the panes of an inspector, the modes of a sheet) | a segmented control (`Picker` with `.pickerStyle(.segmented)`), about five segments at most on iPhone | "Consider a segmented control to switch between closely related subviews … For switching between completely separate sections of an app, use a tab bar instead." |
| The same on macOS, in the main window area | a tab view; a segmented control in a toolbar or inspector pane | "Use a tab view in the main window area — instead of a segmented control — for view switching." |
| Do a scoped task, or adjust the view behind without leaving it | a sheet; on iOS and iPadOS it can be nonmodal, so people keep working in the view behind it | "A sheet helps people perform a scoped task that's closely related to their current context." |

- **A `TabView` inside a sheet or inspector.** No Apple page was found that names this case, so it is not a rule. What the lines above say: a tab bar is for the sections of the app, and Apple's own example of switching subviews inside a sheet (Calendar's New Event) is a segmented control. Try both on a device before choosing.
- Do not rebuild any of these as a row of capsule buttons (section 3).

## 2. Where glass goes

- **On the layer that floats above content**: navigation and controls. Not on rows, cards or backgrounds, the things that scroll as content. Content uses ordinary backgrounds and standard materials. (Apple: sliders and toggles in content turn to glass only while they are being used; that is the system's doing, leave it.)
- **No glass on glass.** On a glass surface, use fills, vibrancy, labels and ordinary bordered buttons. A `.glass` button on a `glassEffect` panel is wrong.
- **No backing plate.** Do not put a material or an opaque fill behind a glass element to "help" it: the glass then has nothing to sample. Selection fills inside a glass control and a dimming layer over bright media are fine.
- **Not an imitation.** `.ultraThinMaterial` or `.black.opacity(0.5)` in a capsule is not Liquid Glass: no bending edge, no label that adapts.
- **Regular by default.** Clear needs all three (Apple): the glass is over media-rich content; a dimming layer would not hurt that content; what sits on the glass is bold and bright. Bright media gets a 35% dark dimming layer, which may be local to the controls; dark media needs none. Do not mix regular and clear in one group.
- **Tint carries meaning**: the primary action of a toolbar or action group, or a state. Tint glass with `.glassEffect(.regular.tint(c))` or `.glassProminent`. `.glassEffect().tint(c)` compiles but tints the view, not the glass.
- **Ordinary text stays unplated**: content text and bar titles get no glass. A status that floats above content (recording, progress) may be a glass element.

## 3. Pick the mechanism

| You need | Use | Avoid |
|---|---|---|
| A button on the floating layer | `.buttonStyle(.glass)` / `.glassProminent` (UIKit `UIButton.Configuration.glass()` / `.prominentGlass()`, AppKit `bezelStyle = .glass`) | `glassEffect` around an ordinary button (fine when the button is part of custom glass geometry: a morphing cluster, a union) |
| Actions in a bar | `toolbar` items; the bar groups them | a hand-made capsule of buttons |
| A segmented choice, slider, toggle | the system control | a rebuilt control, unless the system has none that fits |
| Your own bar above scrolling content | `safeAreaBar(edge:)`; leave the scroll edge effect automatic | an overlay with a material background |
| A temporary surface from a control | `Menu`, `popover`, `confirmationDialog`, `sheet` | an overlay you fade in |
| One floating control the system lacks | `glassEffect` | a material or a translucent fill |
| Several of those near each other | `glassEffect` on each, in one `GlassEffectContainer` | one container per element; one container around the screen |
| Glass switched off while the view stays | `.glassEffect(isOn ? .regular : .identity)` | `if` around the modifier (use `if` when the view itself should go) |

SDK: `.glass` and `.glassProminent` are different types, so `.buttonStyle(cond ? .glass : .glassProminent)` does not compile. Branch around the button.

## 4. Grouping (`examples/01_cluster_morph.swift`, `02_union.swift`)

- A single glass surface needs no container. **Several near each other share one `GlassEffectContainer`**: glass cannot sample other glass, and the container is what lets shapes blend and morph and keeps rendering cheap. Apple warns against many containers and against many uncontained effects alike.
- `GlassEffectContainer(spacing:)` sets how near shapes must be to blend; compare it with your layout spacing. Apple: container spacing larger than the layout spacing blends neighbours at rest; equal or smaller keeps them apart until they move together. Observed (macOS 27.2, 52 pt circles): bridging began at a gap of about half the spacing. Tune on a device.
- `glassEffectUnion(id:namespace:)` makes separate views one glass shape. Give them the same id, namespace, glass variant and shape. The labels are `id:` and `namespace:`.
- Apply `glassEffect` after padding, frame and foreground modifiers.
- Bars group by themselves (iOS, iPadOS, macOS). Split logical groups with `ToolbarSpacer(.fixed)`; hide one item's glass with `.sharedBackgroundVisibility(.hidden)` on the `ToolbarItem` (`04_toolbar_grouping.swift`). The HIG suggests at most three groups.

## 5. Morphing and transitions

Two different things, both from "Applying Liquid Glass to custom views":

**Blending.** Views that stay on screen and move near each other inside one container flow together and apart as their geometry animates. Needs: one container, a spacing that reaches, an animated change of position or size. No IDs.

**Insertion and removal.** A control that appears should grow out of the glass next to it. Needs:

1. the views in the same `GlassEffectContainer`;
2. `.glassEffectID(_:in:)` on each, distinct ids, one shared `@Namespace`;
3. the change that adds or removes them happens in an animated transaction (`withAnimation`, or `.animation(_:value:)` above);
4. the new shape is close enough to another for the transition you chose.

Observed: with the container or the ids missing, the new controls simply appear. Nothing warns you.

```swift
struct ToolCluster: View {
    @State private var isExpanded = false
    @Namespace private var glass
    var body: some View {
        GlassEffectContainer(spacing: 12) {
            HStack(spacing: 12) {
                if isExpanded {
                    Button { } label: { Image(systemName: "pencil").frame(width: 44, height: 44) }
                        .buttonStyle(.plain)
                        .glassEffect(.regular.interactive(), in: .circle)
                        .glassEffectID("pencil", in: glass)
                        .accessibilityLabel("Pencil")
                }
                Button { withAnimation(.bouncy) { isExpanded.toggle() } } label: {
                    Image(systemName: "plus").frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .glassEffect(.regular.interactive(), in: .circle)
                .glassEffectID("toggle", in: glass)
                .accessibilityLabel("Tools")
            }
        }
    }
}
```

- `.glassEffectTransition(.matchedGeometry)` is the default for a shape near another: it grows out of it. `.materialize` appears in place, for shapes far from any other. `.identity`: no transition.
- **Do not fade a glass view (or its parent) in and out as a substitute**: `.transition(.opacity)` or animated `opacity` on it. Glass materializes. UIKit: set `effect` (a `UIGlassEffect`, or `nil`) inside the animation block, and fade only the content.
- `.interactive()` gives pressed-glass feedback to custom glass that people press. It adds no action, role or keyboard behaviour: the view is still a `Button`. AppKit: `effectIsInteractive`, macOS 27.
- Presentations:
  - `Menu` carries its own trigger; the menu grows from it.
  - `popover` and `confirmationDialog`: put the modifier on the control that opens them so the system can anchor there.
  - A sheet from a toolbar button (iOS, iPadOS): `.matchedTransitionSource(id:in:)` on the `ToolbarItem` and `.navigationTransition(.zoom(sourceID:in:))` on the sheet content (`05_sheet_zoom_ios.swift`).
  - Apple (iOS 26): a sheet at a partial detent is glass and becomes opaque at full height. Leave `presentationBackground` off unless you mean to replace that.

## 6. Custom controls (`examples/03_custom_control.swift`)

1. First check that no system control does it; prefer a custom style on a system control.
2. One glass surface for the control. Selection, track and thumb inside it are fills (`.tint.opacity(0.3)`, `.quaternary`), not more glass.
3. It is still a control: a `Button` or a proper accessibility representation, a label for symbol-only parts, selected traits, a `contentShape`, keyboard and focus behaviour.
4. Target size per the HIG (default / minimum): 44 / 28 pt on iOS, iPadOS and watchOS, 28 / 20 on macOS, 66 / 56 on tvOS. Size the label, not a frame outside the button.

## 7. Shape (`examples/07_concentric.swift`)

- Capsule is the default glass shape; circles and rounded rectangles are normal too. Use the shape that fits the component.
- A rounded shape nested in a rounded container should be concentric with it, not carry its own hard-coded radius. For uniform insets that works out to inner radius = container radius − padding.
- SwiftUI: `ConcentricRectangle()`, `ConcentricRectangle(corners: .concentric(minimum: 12), isUniform: true)`, `.rect(corners: .concentric)`, with `.containerShape(_:)` on the parent.
- UIKit: `view.cornerConfiguration = .capsule()` or `.corners(radius: .containerConcentric(minimum: 8))`. AppKit: `NSGlassEffectView.cornerRadius` (uniform).
- SDK: `.rect(corner: .containerConcentric)`, shown in WWDC25 session 323, does not compile. `.containerConcentric` is the UIKit/AppKit name.

## 8. Bars and edges (`examples/06_bars_edges.swift`)

- A scroll edge effect takes the place of a bar background. **Leave it automatic**; you need no modifier for that. Apple: text that is not inside a glass control needs the more opaque edge. Observed: with `.soft`, rows stayed faintly readable behind a bare title in a custom bar. One edge effect per pane.
- `backgroundExtensionEffect()` on a hero image or tinted background lets it continue under a sidebar or inspector; text and controls go in an overlay above it.
- Tab bar (`examples/13_tab_bar_ios.swift`): `TabView` with a `Tab(role: .search)`, `tabBarMinimizeBehavior(.onScrollDown)` (iPhone), `tabViewBottomAccessory` for app-wide controls such as playback (not macOS).
- 27: `visibilityPriority` (macOS from 26.1), `ToolbarOverflowMenu`, `.topBarPinnedTrailing`, `toolbarMinimizationBehavior`.
- SDK exceptions: `ToolbarSpacer` and `sharedBackgroundVisibility` do not exist on tvOS or watchOS; the search behaviour `.minimize` does not exist on macOS; toolbar `matchedTransitionSource` is iOS and iPadOS. Typecheck on every platform you ship.

## 9. Accessibility (`examples/09_accessibility.swift`)

- The system changes glass itself under Reduce Transparency, Increase Contrast and Reduce Motion. **Do not swap the glass out under those settings** (to `.identity` or a material).
- Yours to handle: your own animations around the glass (under Reduce Motion a short dissolve or no animation is fine, as long as the change stays understandable); the contrast of what you draw on glass, checked on light, dark and moving backdrops; legibility on clear glass; labels, traits, focus and target sizes of custom controls; Dynamic Type.
- Look at the result with each setting, and at both ends of the user's clear/tinted setting.

## 10. UIKit and AppKit (`examples/10_uikit.swift`, `11_appkit.swift`)

Use the framework the view already lives in: all three draw the same material. "None found" means no public API was found in the 27.2 SDK, which is weaker evidence than a declaration.

| | SwiftUI | UIKit | AppKit |
|---|---|---|---|
| Variants | regular, clear (+ identity) | regular, clear | regular, clear |
| Shape of the glass | any `Shape` | `cornerConfiguration` | uniform `cornerRadius` |
| Container (blending by proximity) | `GlassEffectContainer` | `UIVisualEffectView` with `UIGlassContainerEffect` | `NSGlassEffectContainerView` |
| Union of views; ID-based insertion morph | `glassEffectUnion`, `glassEffectID` | none found | none found |
| Setter for a glass sheet background | none (`Glass` is not a `ShapeStyle`); the system sheet is already glass at a partial detent | `backgroundEffect` on `UISheetPresentationController`, iOS 26.1, not Catalyst | none found |
| Built-in prominent clear button | none (`.glass(.clear)` is not prominent) | `.prominentClearGlass()` | none found |
| A view of yours joining the scroll edge effect | as a bar, via `safeAreaBar` | any view, via `UIScrollEdgeElementContainerInteraction` | none found (accessories choose an edge style) |

- UIKit: content goes in the effect view's `contentView`; glass views that should blend go in the `contentView` of a `UIVisualEffectView` whose effect is `UIGlassContainerEffect`. To change tint, assign a new `UIGlassEffect`.
- AppKit: what should appear inside the glass is `NSGlassEffectView.contentView`.

## 11. Names that do not exist

SDK: each expression fails to typecheck for iOS against the 27.2 SDK (a missing overload, a wrong label, a type mismatch or an unavailable API; `check.sh` runs them). Several come from Apple's own sessions and tools.

| Wrong | Right |
|---|---|
| `glassEffect(_:in:isEnabled:)` | `glassEffect(_:in:)`; `.identity` to switch off |
| `.glassEffect().interactive()` | `.glassEffect(.regular.interactive())` |
| `.glassEffect(.thick)`, `.thin` | `Glass` has no thickness |
| `.rect(corner: .containerConcentric)`, `.rect(corners: .containerConcentric)` | `.rect(corners: .concentric)`, `ConcentricRectangle` |
| `scrollExtensionMode(.underSidebar)` | `backgroundExtensionEffect()` |
| `glassBackgroundEffect()` on iOS or macOS | visionOS only |
| `toolbarMinimizeBehavior(_:)` | `toolbarMinimizationBehavior(_:for:)` |
| `searchToolbarBehavior(.minimized)` | `.minimize` (not macOS) |
| `Spacer(.fixed)` | `ToolbarSpacer(.fixed)` in a toolbar |
| `.buttonStyle(.glassProminent(.clear))` | `.glass(.clear)` exists, and is not prominent |
| `.presentationBackground(Glass.regular)`, `.background(Glass.regular)` | `Glass` is not a `ShapeStyle` |
| `.buttonStyle(cond ? .glass : .glassProminent)` | branch |

## 12. Before you hand it over

1. Could a system component do this? Is an override interfering with system glass?
2. Is glass only on the floating layer, with no glass stacked on glass and no backing plate behind it?
3. Do custom glass elements that sit near each other share one container? Are bar items in logical groups?
4. Where controls appear, disappear or swap, do they grow out of their neighbours (section 5), and no glass view fades by opacity?
5. Regular, unless the three clear conditions hold. Tint only where it means something; one prominent action per toolbar or action group.
6. Nested rounded shapes concentric.
7. Typechecked for every platform and deployment target you ship (`check.sh` shows how, with no simulator). No glass API on visionOS.
8. Looked at: at rest and scrolled, over light and dark content, at a compact width, with Reduce Motion, Reduce Transparency, Increase Contrast and large text.

To see a rule working, run Glass Playground (`-demo <name>` opens a screen at launch): each screen is one rule as a labelled Don't / Do pair.

| Section | Screen (`-demo` name) |
|---|---|
| 0 Facts; 2 regular, clear, tint | Variants and size (`variants`) |
| 2 Where glass goes | Layering mistakes (`layering`), Clear glass over media (`clearOverMedia`) |
| 4 Grouping | Merging and spacing (`spacing`), Union (`union`), Toolbar grouping (`toolbar`) |
| 5 Morphing and transitions | Morphing (`morph`), Presentations from their source (`presentations`) |
| 6 Custom controls | Custom controls (`controls`) |
| 7 Shape | Concentric shapes (`concentric`) |
| 8 Bars and edges | Custom bars and scroll edges (`bars`), Background extension (`backgroundExtension`), Tab bar and accessory (`tabBar`, iOS) |
| 9 Accessibility | Accessibility settings (`accessibility`) |
| 10 UIKit and AppKit | UIKit glass (`uikit`, iOS), AppKit glass (`appkit`, macOS) |

Not affiliated with Apple. Liquid Glass is Apple's design; names here come from the public SDKs, guidance from Apple's public sessions and documentation.
