// Tab bar: top-level sections of the app, a search tab, a bar that shrinks on scroll and an
// accessory for something that belongs to the whole app. iOS and iPadOS 26.
// The tab bar is system glass: no glassEffect, no background, no custom capsule anywhere here.
import SwiftUI

struct AppTabs: View {
    @State private var query = ""

    var body: some View {
        TabView {
            Tab("Library", systemImage: "square.stack") { LibraryPage(title: "Library") }
            Tab("Shared", systemImage: "person.2") { LibraryPage(title: "Shared") }
            // The search tab is drawn apart from the others and grows into the search field.
            Tab(role: .search) {
                NavigationStack {
                    List { Text(query.isEmpty ? "Type to search" : "Results for \(query)") }
                        .navigationTitle("Search")
                }
            }
        }
        .searchable(text: $query)
        .tabBarMinimizeBehavior(.onScrollDown)        // iPhone: the bar shrinks while content scrolls
        .tabViewBottomAccessory { RenderStatus() }    // app-wide, not about the current selection
    }
}

private struct LibraryPage: View {
    let title: LocalizedStringKey
    var body: some View {
        NavigationStack {
            List(0..<40, id: \.self) { Text("Document \($0)") }
                .navigationTitle(title)
                // Actions on this view go in its toolbar, not in the tab bar.
                .toolbar { ToolbarItem(placement: .primaryAction) { Button("New", systemImage: "plus") { } } }
        }
    }
}

private struct RenderStatus: View {
    // .inline: the accessory sits inside the minimized bar and has little room.
    @Environment(\.tabViewBottomAccessoryPlacement) private var placement
    @State private var isPaused = false

    var body: some View {
        HStack {
            Image(systemName: "waveform").accessibilityHidden(true)
            if placement != .inline { Text(isPaused ? "Paused" : "Rendering").lineLimit(1) }
            Spacer()
            Button(isPaused ? "Resume" : "Pause", systemImage: isPaused ? "play.fill" : "pause.fill") { isPaused.toggle() }
                .labelStyle(.iconOnly)
        }
        .padding(.horizontal)
    }
}
