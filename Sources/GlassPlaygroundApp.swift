import SwiftUI

@main
struct GlassPlaygroundApp: App {
    var body: some Scene {
        WindowGroup { RootView() }
            #if os(macOS)
            .defaultSize(width: 900, height: 700)
            .defaultPosition(.topLeading)
            #endif
    }
}

struct RootView: View {
    // `-demo morph` opens a screen at launch; `-autoplay YES` toggles its state slowly, for review captures.
    @State private var selection = UserDefaults.standard.string(forKey: "demo").flatMap(Demo.init(rawValue:)).flatMap { $0.isAvailable ? $0 : nil }

    var body: some View {
        NavigationSplitView {
            List(selection: $selection) {
                ForEach(Demo.Section.allCases) { section in
                    Section(section.title) {
                        ForEach(section.demos) { demo in
                            NavigationLink(value: demo) { Label(demo.title, systemImage: demo.symbol) }
                        }
                    }
                }
            }
            .navigationTitle("Liquid Glass")
        } detail: {
            NavigationStack {
                if let selection {
                    selection.destination.navigationTitle(selection.title)
                        .accessibilityIdentifier("screen-\(selection.rawValue)")
                } else {
                    ContentUnavailableView("Choose an example", systemImage: "drop")
                }
            }
        }
    }
}
