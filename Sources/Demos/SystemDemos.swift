import SwiftUI

/// Scrolling content for screens whose subject is a system bar.
private struct FillerContent: View {
    var body: some View {
        ForEach(0..<6, id: \.self) { _ in
            SplitBackdrop().frame(height: 160).clipShape(.rect(cornerRadius: 20))
        }
    }
}

// MARK: Toolbar grouping

struct ToolbarDemo: View {
    @State private var usesSpacer = true
    @State private var hidesStatusBackground = true
    @State private var lastAction = "none"

    var body: some View {
        DemoScroll(action: "Look at the bar at the top, then flip the two switches.",
                   look: "Undo and Redo share one glass shape because they are one group. With the spacer on, Share gets its own. The cloud is status, so the second switch hides its glass with sharedBackgroundVisibility(.hidden). Done has the confirm role and the confirmation placement, and the system tints it. None of it is drawn by hand; the system may regroup when space is short.") {
            OptionsCard {
                Toggle("ToolbarSpacer(.fixed) between Undo/Redo and Share", isOn: $usesSpacer)
                Toggle("Status item without glass (sharedBackgroundVisibility)", isOn: $hidesStatusBackground)
                LabeledContent("Last action", value: lastAction)
            }
            FillerContent()
        }
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button("Undo", systemImage: "arrow.uturn.backward") { lastAction = "Undo" }
                Button("Redo", systemImage: "arrow.uturn.forward") { lastAction = "Redo" }
            }
            if usesSpacer { ToolbarSpacer(.fixed, placement: .primaryAction) }
            ToolbarItem(placement: .primaryAction) {
                Button("Share", systemImage: "square.and.arrow.up") { lastAction = "Share" }.badge(2)
            }
            ToolbarItem(placement: .primaryAction) {
                Image(systemName: "checkmark.icloud").accessibilityLabel("Saved")
            }
            .sharedBackgroundVisibility(hidesStatusBackground ? .hidden : .automatic)
            ToolbarItem(placement: .confirmationAction) {
                Button("Done", systemImage: "checkmark", role: .confirm) { lastAction = "Done" }
            }
        }
    }
}

// MARK: Presentations from their source

struct PresentationsDemo: View {
    @State private var showsSheet = false
    @State private var showsDialog = false
    @State private var showsPopover = false
    @State private var keepsGlassSheet = true
    @Namespace private var zoom

    #if os(macOS)
    private static let action: LocalizedStringKey = "Click the three glass circles, then Inspector in the toolbar."
    #else
    private static let action: LocalizedStringKey = "Tap the three glass circles, then Inspector in the bar. Drag the sheet up to full height and back."
    #endif

    var body: some View {
        DemoScroll(action: Self.action,
                   look: "The menu, the dialog and the popover grow out of the circle that was tapped. On iPhone and iPad the sheet zooms out of the Inspector button, is glass at half height and turns opaque at full height; with the switch off, a custom presentationBackground makes it opaque from the start.") {
            Stage(.plain, "menu · confirmation dialog · popover, each attached to its button") {
                GlassEffectContainer(spacing: 16) {
                    HStack(spacing: 16) {
                        Menu {
                            Button("Duplicate", systemImage: "plus.square.on.square") {}
                            Button("Rename", systemImage: "pencil") {}
                        } label: {
                            IconLabel(title: "More", systemImage: "ellipsis")
                        }
                        .buttonStyle(.plain)
                        .glassEffect(.regular.interactive(), in: .circle)

                        Button(role: .destructive) { showsDialog = true } label: {
                            IconLabel(title: "Delete", systemImage: "trash")
                        }
                        .buttonStyle(.plain)
                        .glassEffect(.regular.interactive(), in: .circle)
                        .confirmationDialog("Delete this object?", isPresented: $showsDialog) {
                            Button("Delete", role: .destructive) {}
                        }

                        Button { showsPopover = true } label: { IconLabel(title: "Info", systemImage: "info") }
                            .buttonStyle(.plain)
                            .glassEffect(.regular.interactive(), in: .circle)
                            .popover(isPresented: $showsPopover) {
                                // Kept as a popover on iPhone on purpose, so its origin is visible; the default there is a sheet.
                                Text("A popover from its source.").padding().presentationCompactAdaptation(.popover)
                            }
                    }
                }
            }
            OptionsCard {
                Toggle("Keep the sheet's glass (off: presentationBackground)", isOn: $keepsGlassSheet)
            }
            FillerContent()
        }
        .toolbar {
            #if os(iOS)
            ToolbarItem(placement: .bottomBar) {
                Button("Inspector", systemImage: "slider.horizontal.3") { showsSheet = true }
            }
            .matchedTransitionSource(id: "inspector", in: zoom)
            #else
            ToolbarItem { Button("Inspector", systemImage: "slider.horizontal.3") { showsSheet = true } }
            #endif
        }
        .sheet(isPresented: $showsSheet) {
            InspectorSheet(keepsGlass: keepsGlassSheet)
                #if os(iOS)
                .navigationTransition(.zoom(sourceID: "inspector", in: zoom))
                #endif
        }
    }
}

private struct InspectorSheet: View {
    let keepsGlass: Bool
    @Environment(\.dismiss) private var dismiss
    @State private var opacity = 0.8

    var body: some View {
        NavigationStack {
            Form {
                Slider(value: $opacity) { Text("Opacity") }
                LabeledContent("Blend", value: "Normal")
            }
            .scrollContentBackground(keepsGlass ? .hidden : .automatic)
            .navigationTitle("Inspector")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark", role: .close) { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .modifier(OpaqueSheet(isEnabled: !keepsGlass))
    }
}

/// The mistake to compare against: a custom presentation background replaces the sheet's glass.
private struct OpaqueSheet: ViewModifier {
    let isEnabled: Bool
    func body(content: Content) -> some View {
        if isEnabled { content.presentationBackground(.background) } else { content }
    }
}

// MARK: Custom bars and scroll edges

struct BarsDemo: View {
    enum Edge: String, CaseIterable, Identifiable {
        case automatic = "Automatic", soft = "Soft", hard = "Hard"
        var id: Self { self }
        var style: ScrollEdgeEffectStyle {
            switch self {
            case .automatic: .automatic
            case .soft: .soft
            case .hard: .hard
            }
        }
    }
    @State private var edge = Edge.automatic
    @State private var count = 40

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Brief(action: "Scroll both lists. Then try Soft and Hard; Automatic is the one to ship unless there is a reason.",
                  look: "Under Don\u{2019}t, the bar is a slab of material laid over the rows and covers part of the first one. Under Do, the list starts below the bar, and rows blur and fade as they pass under it. With Soft, rows stay faintly readable behind the bare Layers title: Apple says text outside glass controls needs the more opaque edge, which Automatic and Hard give.")
            Picker("Scroll edge effect", selection: $edge) {
                ForEach(Edge.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            Compare {
                pane(.dont, "the bar as an overlay with a material background") {
                    LayerList(count: count).overlay(alignment: .top) { LayersBar(count: $count).background(.regularMaterial) }
                }
                pane(.good, "safeAreaBar(edge: .top) and scrollEdgeEffectStyle") {
                    LayerList(count: count)
                        .safeAreaBar(edge: .top) { LayersBar(count: $count) }
                        .scrollEdgeEffectStyle(edge.style, for: .top)
                }
            }
        }
        .padding()
        .frame(maxWidth: 900)
        .frame(maxWidth: .infinity)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private func pane(_ verdict: Verdict, _ caption: LocalizedStringKey, @ViewBuilder list: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            list()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(.background.secondary)
                .clipShape(.rect(cornerRadius: 20))
            VerdictCaption(verdict: verdict, caption: caption)
        }
    }
}

private struct LayersBar: View {
    @Binding var count: Int
    var body: some View {
        HStack {
            Text("Layers (\(count))").font(.headline)
            Spacer()
            Button("Add", systemImage: "plus") { count += 1 }.buttonStyle(.glass)
        }
        .padding(.horizontal).padding(.vertical, 8)
    }
}

private struct LayerList: View {
    let count: Int
    private static let colors: [Color] = [.pink, .orange, .yellow, .green, .teal, .blue, .purple]
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(1...count, id: \.self) { number in
                    HStack(spacing: 12) {
                        RoundedRectangle(cornerRadius: 8).fill(Self.colors[number % Self.colors.count])
                            .frame(width: 44, height: 44)
                        Text("Layer \(number)").font(.body.weight(.medium))
                        Spacer()
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.vertical, 8)
        }
    }
}

// MARK: Background extension

struct BackgroundExtensionDemo: View {
    @State private var extends = true

    var body: some View {
        ScrollView {
            LinearGradient(colors: [.orange, .pink, .purple], startPoint: .leading, endPoint: .trailing)
                .frame(height: 320)
                .overlay {
                    Image(systemName: "mountain.2.fill").font(.system(size: 120))
                        .foregroundStyle(.white.opacity(0.8)).accessibilityHidden(true)
                }
                .backgroundExtensionEffect(isEnabled: extends)
                .overlay(alignment: .bottomLeading) {
                    Text("Hero").font(.largeTitle.bold()).foregroundStyle(.white).padding()
                }
            VStack(alignment: .leading, spacing: 12) {
                Label("iPad or Mac, with the sidebar showing: flip the switch.", systemImage: "hand.tap")
                Label("On: the hero's colours continue under the sidebar, mirrored and blurred, so the sidebar glass has something to sit on. Off: the hero stops at the sidebar's edge. Where the sidebar is collapsed (iPhone, a narrow window) there is nothing to extend under.", systemImage: "eye")
                OptionsCard { Toggle("backgroundExtensionEffect()", isOn: $extends) }
            }
            .font(.callout)
            .padding()
        }
        .ignoresSafeArea(edges: .top)
    }
}

// MARK: Tab bar and accessory

#if os(iOS)
struct TabBarDemo: View {
    @State private var isPresented = false

    var body: some View {
        DemoScroll(action: "Open the tab view, scroll down, scroll back up, then tap the search tab.",
                   look: "On iPhone, scrolling down shrinks the tab bar and the accessory moves into the bar beside it, keeping only its waveform and Pause button. The separate search button grows into the search field. On iPad the tab bar sits at the top and does not minimize.") {
            Button("Open the tab view", systemImage: "dock.rectangle") { isPresented = true }
                .buttonStyle(.borderedProminent).controlSize(.large)
        }
        .fullScreenCover(isPresented: $isPresented) { TabBarScreen() }
    }
}

private struct TabBarScreen: View {
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    var body: some View {
        TabView {
            Tab("Library", systemImage: "square.stack") { page("Library") }
            Tab("Shared", systemImage: "person.2") { page("Shared") }
            Tab(role: .search) {
                NavigationStack {
                    List { Text(query.isEmpty ? "Type to search" : "Results for \(query)") }
                        .navigationTitle("Search")
                        .toolbar { closeButton }
                }
            }
        }
        .searchable(text: $query)
        .tabBarMinimizeBehavior(.onScrollDown)
        .tabViewBottomAccessory { Accessory() }
    }

    private func page(_ title: LocalizedStringKey) -> some View {
        NavigationStack {
            ScrollView { VStack(spacing: 16) { FillerContent(); FillerContent() }.padding() }
                .navigationTitle(title)
                .toolbar { closeButton }
        }
    }

    private var closeButton: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Close", systemImage: "xmark", role: .close) { dismiss() }
        }
    }

    private struct Accessory: View {
        @Environment(\.tabViewBottomAccessoryPlacement) private var placement
        @State private var isPaused = false
        var body: some View {
            HStack {
                Image(systemName: "waveform")
                if placement != .inline { Text(isPaused ? "Paused" : "Now rendering").lineLimit(1) }
                Spacer()
                Button(isPaused ? "Resume" : "Pause", systemImage: isPaused ? "play.fill" : "pause.fill") { isPaused.toggle() }
                    .labelStyle(.iconOnly)
            }
            .padding(.horizontal)
        }
    }
}
#endif
