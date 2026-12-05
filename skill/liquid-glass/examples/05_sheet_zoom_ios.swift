// Technique: a sheet that zooms out of its toolbar button (source on the ToolbarItem, transition
// on the sheet content); no presentationBackground, so the system sheet material stays.
// iOS/iPadOS 26+ (toolbar matchedTransitionSource is unavailable on macOS).
import SwiftUI

struct InspectorSheetHost: View {
    @State private var showsInspector = false
    @Namespace private var zoom
    var body: some View {
        NavigationStack {
            Color.clear
                .toolbar {
                    ToolbarItem(placement: .bottomBar) {
                        Button("Inspector", systemImage: "slider.horizontal.3") { showsInspector = true }
                    }
                    .matchedTransitionSource(id: "inspector", in: zoom)
                }
                .sheet(isPresented: $showsInspector) {
                    NavigationStack {
                        Form { Text("Properties") }
                            .scrollContentBackground(.hidden)
                    }
                    .presentationDetents([.medium, .large])   // no presentationBackground: keep the glass
                    .navigationTransition(.zoom(sourceID: "inspector", in: zoom))
                }
        }
    }
}

struct DeleteButton: View {
    @State private var confirms = false
    var body: some View {
        Button("Delete", systemImage: "trash", role: .destructive) { confirms = true }
            .confirmationDialog("Delete object?", isPresented: $confirms) {   // on the button, so the system can anchor it there
                Button("Delete", role: .destructive) { }
            }
    }
}
