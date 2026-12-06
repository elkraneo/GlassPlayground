# Glass Playground: examples of Apple's Liquid Glass

![Translucent shapes blending into each other, made with Shapemoss](docs/hero.png)

Side-by-side examples of Apple's Liquid Glass, done wrong and done right, for iOS, iPadOS and macOS 27. Plus a skill that teaches coding agents the same rules.

Every screen is one rule. It tells you what to do, what to look for, and labels each specimen **Don't** or **Do**.

![Regular, clear and tinted glass adapting as light, dark and colour slide under them](docs/variants.gif)

## Why

Agents (and people) asked to "add Liquid Glass" tend to put a material or `glassEffect` on everything, and skip the parts that make it liquid: grouping, morphing, the system components that are already glass. The API names in circulation are also unreliable; several from Apple's own sessions do not compile.

Everything here was typechecked against the Xcode 27.2 SDKs and looked at on a device.

## Screens

| Screen | What it shows |
|---|---|
| Morphing | controls that just appear, against the liquid morph (container, IDs, animation); slow motion |
| Merging and spacing | when shapes in a container start to join |
| Union | the same two buttons with and without a union id |
| Variants and size | regular, clear, tinted, identity; interactive; small against large |
| Custom controls | glass on glass against the system picker; the one-surface technique for controls the system lacks |
| Concentric shapes | a fixed radius against a concentric one |
| Toolbar grouping | groups, spacers, a status item without glass, the confirm role, a badge |
| Presentations | menu, dialog, popover and sheet growing out of their source |
| Custom bars and scroll edges | an overlay with a material against `safeAreaBar`; automatic, soft and hard edges |
| Background extension | a hero image continuing under the sidebar |
| Tab bar and accessory | minimize, bottom accessory, search tab (iOS) |
| Layering mistakes | glass in the content layer, imitations, stacked materials, tint everywhere |
| Clear glass over media | no dimming, 35% dimming, regular |
| Accessibility settings | what the system changes by itself |
| UIKit glass, AppKit glass | `UIGlassEffect` and `NSGlassEffectView` in their containers |

![Morphing in slow motion](docs/morph.gif)

![Three glass circles: separate on their own, fusing like drops inside a container](docs/merging.gif)

## Run it

Needs Xcode 27 and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```sh
xcodegen generate
open GlassPlayground.xcodeproj
```

To run on a device, put your team and a bundle prefix in `Local.xcconfig` first (see `Config.xcconfig`). Plain SwiftUI, no dependencies.

Useful launch arguments: `-demo morph` opens a screen, `-autoplay YES` toggles the morph slowly, `-distance 12 -spacing 40` set the sliders of Merging and spacing. `UITests/ScreenCaptureTests.swift` captures every screen on a connected device.

## The skill

[`skill/liquid-glass`](skill/liquid-glass) is an agent skill: one `SKILL.md` with the rules, example files, and `check.sh`. The script typechecks the examples (iOS and macOS at 26.0 and 27.0, the custom-glass ones also on tvOS and watchOS) and confirms that every name in the skill's wrong-names table is rejected by the compiler. No simulator needed.

```sh
# from the repo root; a link, so `git pull` updates the skill (remove an earlier copy first)
ln -s "$PWD/skill/liquid-glass" ~/.claude/skills/liquid-glass     # Claude Code
ln -s "$PWD/skill/liquid-glass" ~/.agents/skills/liquid-glass     # Codex and others
```

The skill loads by itself when a task mentions Liquid Glass or is about a bar, tab view, sheet, inspector or custom row of controls on OS 26 or 27. To be sure, name it: "use the liquid-glass skill".

A small test, one run per cell, so an indication and no more: the same small model (Claude Haiku, no tools) wrote three screens with and without the skill as its only guidance. Every file compiled. Without the skill, two of three had a layering mistake: a custom bar laid over the list with a soft edge behind bare text, and glass buttons on a glass panel. With it, none did (`safeAreaBar` with the automatic edge; bordered buttons on the panel). The answers were read, not run. The skill was also reviewed adversarially by a second model against the SDK, and corrected.

## What is and is not verified

- Names and availability: typechecked against the Xcode 27.2 SDKs (`skill/liquid-glass/check.sh`).
- Look and motion: checked by eye on macOS 27.2 and an iPhone on iOS 27.
- "Shapes join at about half the container spacing" is an observation with 52 pt circles on macOS, not a documented rule.
- Not covered yet: how any of this looks on tvOS and watchOS, toolbar overflow, migrating an app with legacy bar backgrounds.

## Sources

WWDC25 sessions 219, 356, 323, 284 and 310; Apple's articles "Adopting Liquid Glass" and "Applying Liquid Glass to custom views"; the Human Interface Guidelines; the SDK interfaces.

Not affiliated with Apple. Liquid Glass is Apple's design language.

## Licence

MIT. See [LICENSE](LICENSE).
