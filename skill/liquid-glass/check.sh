#!/bin/zsh
# Checks names and availability against the installed SDKs. No simulator and no project build.
#   1. every file in examples/ typechecks on the platforms listed for it (12_… holds the names
#      SKILL.md cites in prose);
#   2. every expression in the "Names that do not exist" table of SKILL.md fails to typecheck on iOS.
# It proves nothing about how the result looks or moves: for that, run the Glass Playground.
cd "$(dirname "$0")"
work=$(mktemp -d) || exit 2
fail=0
sdk() { case $1 in ios) echo "iphoneos arm64-apple-ios$2";; macos) echo "macosx arm64-apple-macos$2";;
                   tvos) echo "appletvos arm64-apple-tvos$2";; watchos) echo "watchos arm64-apple-watchos$2";; esac }
tc() {  # platform version file
  local a=($(sdk $1 $2)); xcrun --sdk $a[1] --show-sdk-path >/dev/null 2>&1 || { echo "skip  $3 ($1: SDK not installed)"; return; }
  if xcrun --sdk $a[1] swiftc -typecheck -parse-as-library -module-cache-path $work/mc -target $a[2] $3 2>$work/err
  then echo "ok    $3 ($1 $2)"; else echo "FAIL  $3 ($1 $2)"; grep -m3 "error:" $work/err; fail=1; fi
}
# iOS (also iPadOS and Mac Catalyst declarations) and macOS, at 26.0 and 27.0
for f in 01_cluster_morph 02_union 03_custom_control 04_toolbar_grouping 06_bars_edges 07_concentric 08_clear_over_media 09_accessibility; do
  for v in 26.0 27.0; do tc ios $v examples/$f.swift; tc macos $v examples/$f.swift; done
done
for v in 26.0 27.0; do tc ios $v examples/05_sheet_zoom_ios.swift; tc ios $v examples/10_uikit.swift; tc ios $v examples/13_tab_bar_ios.swift; tc macos $v examples/11_appkit.swift; done
tc ios 27.0 examples/12_names_in_prose_ios.swift   # names cited in the prose of SKILL.md
# custom glass on tvOS and watchOS
for f in 01_cluster_morph 02_union 03_custom_control 09_accessibility; do tc tvos 26.0 examples/$f.swift; tc watchos 26.0 examples/$f.swift; done

neg() {  # expression that must NOT compile
  print -r -- "import SwiftUI
struct Probe: View { @State private var flag = true
  var body: some View { $1 } }" > $work/neg.swift
  if xcrun --sdk iphoneos swiftc -typecheck -parse-as-library -module-cache-path $work/mc -target arm64-apple-ios27.0 $work/neg.swift >/dev/null 2>&1
  then echo "FAIL  compiles, but is listed as wrong: $1"; fail=1; else echo "ok    rejected: $1"; fi
}
print -r -- 'import SwiftUI
struct Probe: View { var body: some View { Text("x").glassEffect(.regular.interactive(), in: .capsule) } }' > $work/pos.swift
tc ios 27.0 $work/pos.swift   # the probe wrapper itself compiles
neg 'Text("x").glassEffect(.regular, in: .capsule, isEnabled: flag)'
neg 'Text("x").glassEffect().interactive()'
neg 'Text("x").glassEffect(.thick)'
neg 'Text("x").clipShape(.rect(corner: .containerConcentric))'
neg 'Text("x").clipShape(.rect(corners: .containerConcentric))'
neg 'Text("x").scrollExtensionMode(.underSidebar)'
neg 'Text("x").glassBackgroundEffect()'
neg 'Text("x").toolbarMinimizeBehavior(.onScrollDown)'
neg 'Text("x").searchToolbarBehavior(.minimized)'
neg 'HStack { Spacer(.fixed) }'
neg 'Button("x") { }.buttonStyle(.glassProminent(.clear))'
neg 'Text("x").presentationBackground(Glass.regular)'
neg 'Text("x").background(Glass.regular)'
neg 'Button("x") { }.buttonStyle(flag ? .glass : .glassProminent)'
exit $fail
