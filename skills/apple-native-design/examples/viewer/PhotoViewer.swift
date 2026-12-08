import SwiftUI

@main
struct PhotoStudyApp: App {
    var body: some Scene {
        WindowGroup { PhotoViewer() }
    }
}

struct PhotoViewer: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Namespace private var glassGroup
    @State private var expanded = false
    @State private var enlarged = false
    @State private var saved = false
    @State private var caption = "The Blue Marble"
    @State private var draft = ""
    @State private var editing = false
    @FocusState private var captionFocused: Bool

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading) {
                GeometryReader { space in
                    ZStack {
                        Color.black
                        Image("Earth")
                            .resizable()
                            .scaledToFit()
                            .frame(width: space.size.width, height: space.size.height)
                            .scaleEffect(enlarged ? 1.5 : 1)
                            .accessibilityIdentifier("photo")
                            .accessibilityLabel("Earth seen from Apollo 17, with Africa and Antarctica in sunlight")
                        floatingControls
                            .offset(y: min(space.size.width, space.size.height) * 0.23)
                    }
                    .clipped()
                }
                VStack(alignment: .leading, spacing: 5) {
                    Text(caption).font(.title.bold())
                    Text("Apollo 17 · December 1972").font(.subheadline)
                    Text("Photograph: NASA / Apollo 17 crew").font(.footnote).foregroundStyle(.secondary)
                }
                .padding()
            }
            .navigationTitle("Photo study")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Edit caption") {
                        draft = caption
                        editing = true
                    }
                }
            }
            .sheet(isPresented: $editing) {
                NavigationStack {
                    Form {
                        TextField("Caption", text: $draft)
                            .focused($captionFocused)
                            .accessibilityIdentifier("captionField")
                    }
                        .onAppear { captionFocused = true }
                        .navigationTitle("Edit caption")
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Cancel") { editing = false }
                            }
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Save") {
                                    caption = draft.trimmingCharacters(in: .whitespacesAndNewlines)
                                    editing = false
                                }
                                .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            }
                        }
                }
                .interactiveDismissDisabled(draft != caption)
            }
        }
    }

    @ViewBuilder private var floatingControls: some View {
        if #available(iOS 26, *), !reduceTransparency {
            GlassEffectContainer(spacing: 18) { tools }
        } else {
            tools
        }
    }

    private var tools: some View {
        HStack(spacing: 12) {
            if expanded {
                tool("zoom", enlarged ? "Fit photo" : "Zoom in",
                     symbol: enlarged ? "minus.magnifyingglass" : "plus.magnifyingglass") {
                    enlarged.toggle()
                }
                tool("favorite", saved ? "Remove favorite" : "Add favorite",
                     symbol: saved ? "heart.fill" : "heart") {
                    saved.toggle()
                }
            }
            tool("tools", expanded ? "Hide tools" : "Show tools",
                 symbol: expanded ? "xmark" : "slider.horizontal.3") {
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
                    expanded.toggle()
                }
            }
        }
    }

    @ViewBuilder
    private func tool(_ id: String, _ title: String, symbol: String,
                      action: @escaping () -> Void) -> some View {
        let button = Button(action: action) {
            Image(systemName: symbol)
                .font(.title3)
                .frame(width: 48, height: 48)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(title))
        .accessibilityIdentifier(id)

        if #available(iOS 26, *), !reduceTransparency {
            button
                .glassEffect(.regular.interactive(), in: Circle())
                .glassEffectID(id, in: glassGroup)
        } else {
            button
                .foregroundStyle(.primary)
                .background(Color(uiColor: .systemBackground), in: Circle())
        }
    }
}
