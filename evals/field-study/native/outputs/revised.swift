import SwiftUI

struct ChartScreen: View {
    @State private var expanded = false
    @State private var showsLines = false
    @State private var showsNames = false
    @Namespace private var toolGroup
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ZStack {
            SkyBackground().ignoresSafeArea()
            GeometryReader { space in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Northern sky")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.secondary)
                            Text("Cassiopeia")
                                .font(.system(.largeTitle, design: .serif).weight(.medium))
                                .accessibilityAddTraits(.isHeader)
                        }
                        .padding(.top, 20)
                        Spacer(minLength: 12)
                        ConstellationPlot(lines: showsLines, names: showsNames,
                                          numbered: typeSize.isAccessibilitySize)
                            .frame(maxWidth: 620)
                            .aspectRatio(1.55, contentMode: .fit)
                            .frame(maxWidth: .infinity)
                        if showsNames && typeSize.isAccessibilitySize {
                            VStack(alignment: .leading, spacing: 6) {
                                ForEach(Array(skyStars.enumerated()), id: \.offset) { index, star in
                                    Text("\(index + 1). \(star.name)")
                                }
                            }
                            .font(.body)
                        }
                        Spacer(minLength: 12)
                    }
                    .padding(.horizontal, 20)
                    .frame(minHeight: space.size.height)
                }
            }
        }
        .safeAreaInset(edge: .bottom, alignment: .trailing, spacing: 0) {
            toolContainer
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
        }
        .environment(\.colorScheme, .dark)
    }

    @ViewBuilder private var toolContainer: some View {
        if #available(iOS 26, *), !reduceTransparency {
            GlassEffectContainer(spacing: 18) { toolLayout }
        } else {
            toolLayout
        }
    }

    private var toolLayout: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) { controls }
                .fixedSize(horizontal: true, vertical: false)
            VStack(alignment: .trailing, spacing: 8) { controls }
        }
    }

    @ViewBuilder private var controls: some View {
        if expanded {
            layerToggle("Lines", label: "Constellation lines", id: "lines", isOn: $showsLines)
            layerToggle("Names", label: "Star names", id: "names", isOn: $showsNames)
        }
        let disclosure = Button {
            if reduceMotion {
                expanded.toggle()
            } else {
                withAnimation(.spring(response: 0.36, dampingFraction: 0.86)) { expanded.toggle() }
            }
        } label: {
            Image(systemName: expanded ? "xmark" : "slider.horizontal.3")
                .font(.title3.weight(.medium))
                .frame(minWidth: 50, minHeight: 50)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(expanded ? "Hide chart tools" : "Show chart tools")
        .accessibilityValue(expanded ? "Expanded" : "Collapsed")
        .accessibilityIdentifier("tools")
        surface(disclosure, id: "tools")
    }

    private func layerToggle(_ title: String, label: String, id: String, isOn: Binding<Bool>) -> some View {
        let toggle = Toggle(isOn: isOn) {
            HStack(spacing: 6) {
                Image(systemName: isOn.wrappedValue ? "checkmark.circle.fill" : "circle")
                    .imageScale(.small)
                Text(title)
            }
            .font(.body.weight(.medium))
            .padding(.horizontal, 12)
            .frame(minHeight: 50)
            .contentShape(Capsule())
        }
        .toggleStyle(.button)
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityValue(isOn.wrappedValue ? "On" : "Off")
        .accessibilityIdentifier(id)
        return surface(toggle, id: id)
    }

    @ViewBuilder private func surface<Control: View>(_ control: Control, id: String) -> some View {
        if #available(iOS 26, *), !reduceTransparency {
            control.glassEffect(.regular.interactive(), in: Capsule())
                .glassEffectID(id, in: toolGroup)
        } else {
            control.background(Color(uiColor: .secondarySystemBackground), in: Capsule())
                .overlay { Capsule().strokeBorder(.secondary, lineWidth: 1).allowsHitTesting(false) }
        }
    }
}

private struct SkyStar {
    let name: String
    let x: CGFloat
    let y: CGFloat
    let radius: CGFloat
}

private let skyStars = [
    SkyStar(name: "Segin", x: 0.12, y: 0.25, radius: 2.7),
    SkyStar(name: "Ruchbah", x: 0.32, y: 0.63, radius: 3.4),
    SkyStar(name: "Navi", x: 0.49, y: 0.41, radius: 4),
    SkyStar(name: "Schedar", x: 0.65, y: 0.73, radius: 4.2),
    SkyStar(name: "Caph", x: 0.89, y: 0.47, radius: 3.7)
]

private struct ConstellationPlot: View {
    let lines: Bool
    let names: Bool
    let numbered: Bool

    var body: some View {
        Canvas { context, size in
            let positions = skyStars.map { CGPoint(x: size.width * $0.x, y: size.height * $0.y) }
            if lines {
                var figure = Path()
                figure.addLines(positions)
                context.stroke(figure, with: .color(Color(red: 0.64, green: 0.82, blue: 1)), lineWidth: 2)
            }
            for (i, star) in skyStars.enumerated() {
                let point = positions[i]
                let color: Color = star.name == "Schedar" ? Color(red: 1, green: 0.83, blue: 0.65) : .white
                let halo = CGRect(x: point.x - 12, y: point.y - 12, width: 24, height: 24)
                let light = Gradient(colors: [color.opacity(0.5), color.opacity(0)])
                context.fill(Path(ellipseIn: halo), with: .radialGradient(light, center: point,
                                                                          startRadius: 0, endRadius: 12))
                let disk = CGRect(x: point.x - star.radius, y: point.y - star.radius,
                                  width: 2 * star.radius, height: 2 * star.radius)
                context.fill(Path(ellipseIn: disk), with: .color(color))
                if names {
                    let label = numbered ? String(i + 1) : star.name
                    let text = Text(label).font(numbered ? .system(size: 19, weight: .bold) : .caption.weight(.semibold))
                        .foregroundColor(.white)
                    let below = i == 1 || i == 3
                    let anchor = CGPoint(x: point.x, y: point.y + (below ? 12 : -12))
                    context.draw(text, at: anchor, anchor: below ? .top : .bottom)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Star chart of Cassiopeia. Five bright stars form a W.")
        .accessibilityValue("Constellation lines \(lines ? "on" : "off"). Star names \(names ? skyStars.map(\.name).joined(separator: ", ") : "off").")
    }
}

private struct SkyBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.035, green: 0.06, blue: 0.12),
                                    Color(red: 0.08, green: 0.13, blue: 0.22),
                                    Color(red: 0.035, green: 0.07, blue: 0.13)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            Canvas { context, size in
                // A fixed seed keeps the surrounding sky still while either layer changes.
                var seed: UInt64 = 3481
                func sample() -> CGFloat {
                    seed = seed &* 6364136223846793005 &+ 1
                    return CGFloat(seed >> 32) / CGFloat(UInt32.max)
                }
                for _ in 0..<150 {
                    let x = sample() * size.width
                    let y = sample() * size.height
                    let diameter = 0.7 + sample() * 1.7
                    let bounds = CGRect(x: x, y: y, width: diameter, height: diameter)
                    context.fill(Path(ellipseIn: bounds), with: .color(.white.opacity(0.16 + 0.40 * sample())))
                }
            }
        }
        .accessibilityHidden(true)
    }
}
