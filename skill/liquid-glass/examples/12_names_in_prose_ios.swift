// Not a technique: the names SKILL.md cites in prose and in the "Right" column, so that
// check.sh compiles them too. iOS 27.
import SwiftUI
import UIKit

struct SearchTabs: View {
    @State private var query = ""
    var body: some View {
        TabView {
            Tab("Home", systemImage: "house") {
                NavigationStack {
                    List(0..<20, id: \.self) { Text("Row \($0)") }
                        .toolbar {
                            ToolbarItem(placement: .primaryAction) { Button("Share", systemImage: "square.and.arrow.up") { } }
                                .visibilityPriority(.high)
                            ToolbarItem(placement: .topBarPinnedTrailing) { Button("Done", systemImage: "checkmark") { } }
                            ToolbarOverflowMenu { Button("Duplicate", systemImage: "plus.square.on.square") { } }
                        }
                        .toolbarMinimizationBehavior(.onScrollDown, for: .navigationBar)
                }
            }
            Tab(role: .search) { Text("Search") }
        }
        .searchable(text: $query)
        .tabBarMinimizeBehavior(.onScrollDown)
        .searchToolbarBehavior(.minimize)
        .tabViewBottomAccessory { Text("Now playing") }
    }
}

struct ShapesAndStyles: View {
    var isOn: Bool
    @State private var pane = 0
    var body: some View {
        VStack {
            Picker("Pane", selection: $pane) { Text("Blend").tag(0); Text("Fill").tag(1) }.pickerStyle(.segmented)
            Button("Clear") { }.buttonStyle(.glass(.clear))
            Text("Concentric").padding().background(.tint.opacity(0.3), in: .rect(corners: .concentric))
            Text("Switchable").padding().glassEffect(isOn ? .regular : .identity)
            Text("Far away").padding().glassEffect().glassEffectTransition(.materialize)
        }
        .containerShape(.rect(cornerRadius: 28))
    }
}

func uikitNames(view: UIView, sheet: UISheetPresentationController) {
    view.cornerConfiguration = .corners(radius: .containerConcentric(minimum: 8))
    _ = UIButton(configuration: .glass())
    _ = UIButton(configuration: .prominentClearGlass())
    if #available(iOS 26.1, *) { sheet.backgroundEffect = UIGlassEffect(style: .regular) }
}
