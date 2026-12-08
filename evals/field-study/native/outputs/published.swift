import SwiftUI

struct ChartScreen: View {
    @State private var expanded = false
    @State private var showsLines = false
    @State private var showsNames = false
    @Namespace private var surfaces
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var opaqueControls
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        GeometryReader { space in
            ZStack(alignment: .bottomTrailing) {
                LinearGradient(colors: [Color(red: 0.035, green: 0.055, blue: 0.11),
                                        Color(red: 0.065, green: 0.135, blue: 0.21),
                                        Color(red: 0.055, green: 0.09, blue: 0.15)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()
                SkyBackground().ignoresSafeArea().accessibilityHidden(true)

                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Northern sky")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(Color(red: 0.72, green: 0.83, blue: 0.89))
                        Text("Cassiopeia")
                            .font(.system(.largeTitle, design: .serif).weight(.medium))
                            .accessibilityAddTraits(.isHeader)
                        CassiopeiaMap(lines: showsLines, names: showsNames,
                                      indexed: textSize.isAccessibilitySize)
                            .frame(height: max(145, min(space.size.width * 0.92,
                                                       space.size.height * 0.49)))
                        if textSize.isAccessibilitySize && showsNames {
                            VStack(alignment: .leading, spacing: 5) {
                                ForEach(Array(skyStars.enumerated()), id: \.offset) { index, star in
                                    Text("\(index + 1). \(star.name)")
                                        .font(.body)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                    .padding(.bottom, expanded ? (textSize.isAccessibilitySize ? 260 : 190) : 84)
                }
                group
                    .padding(.trailing, 16)
                    .padding(.bottom, 10)
            }
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder private var group: some View {
        if #available(iOS 26, *), !opaqueControls {
            GlassEffectContainer(spacing: 18) { toolStack }
        } else {
            toolStack
        }
    }

    private var toolStack: some View {
        VStack(alignment: .trailing, spacing: 10) {
            if expanded {
                layer("Lines", name: "Constellation lines", id: "lines", isOn: $showsLines)
                layer("Names", name: "Star names", id: "names", isOn: $showsNames)
            }
            surface("tools") {
                Button {
                    withAnimation(reduceMotion ? nil : .spring(response: 0.42, dampingFraction: 0.84)) {
                        expanded.toggle()
                    }
                } label: {
                    Label("Tools", systemImage: expanded ? "chevron.down" : "slider.horizontal.3")
                        .padding(.horizontal, 15)
                        .padding(.vertical, 5)
                        .frame(minWidth: 48, minHeight: 48)
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Chart tools")
                .accessibilityValue(expanded ? "Expanded" : "Collapsed")
                .accessibilityIdentifier("tools")
            }
        }
        .font(.body.weight(.medium))
    }

    private func layer(_ title: String, name: String, id: String, isOn: Binding<Bool>) -> some View {
        surface(id) {
            Toggle(isOn: isOn) {
                HStack(spacing: 8) {
                    Image(systemName: isOn.wrappedValue ? "checkmark.circle.fill" : "circle")
                    Text(title)
                }
                .padding(.horizontal, 15)
                .padding(.vertical, 5)
                .frame(minWidth: 48, minHeight: 48)
                .contentShape(Capsule())
            }
            .toggleStyle(.button)
            .buttonStyle(.plain)
            .accessibilityLabel(Text(name))
            .accessibilityValue(isOn.wrappedValue ? "On" : "Off")
            .accessibilityIdentifier(id)
        }
    }

    @ViewBuilder private func surface<Content: View>(_ id: String,
                                                      @ViewBuilder content: () -> Content) -> some View {
        if #available(iOS 26, *), !opaqueControls {
            content()
                .glassEffect(.regular.interactive(), in: Capsule())
                .glassEffectID(id, in: surfaces)
                .glassEffectTransition(.matchedGeometry)
        } else {
            content()
                .background(Color(uiColor: .secondarySystemBackground), in: Capsule())
                .overlay(Capsule().strokeBorder(.primary.opacity(0.4), lineWidth: 1)
                    .allowsHitTesting(false))
        }
    }
}

private struct MapStar {
    let name: String
    let x: CGFloat
    let y: CGFloat
    let radius: CGFloat
}

private let skyStars = [
    MapStar(name: "Segin", x: 0.11, y: 0.37, radius: 2.5),
    MapStar(name: "Ruchbah", x: 0.30, y: 0.56, radius: 3.5),
    MapStar(name: "Navi", x: 0.50, y: 0.40, radius: 4.0),
    MapStar(name: "Schedar", x: 0.68, y: 0.63, radius: 4.0),
    MapStar(name: "Caph", x: 0.89, y: 0.36, radius: 3.5)
]

private struct CassiopeiaMap: View {
    let lines: Bool
    let names: Bool
    let indexed: Bool
    @Environment(\.colorSchemeContrast) private var contrast
    @ScaledMetric(relativeTo: .caption) private var labelSize = 13.0

    var body: some View {
        Canvas { context, size in
            let points = skyStars.map { CGPoint(x: $0.x * size.width, y: $0.y * size.height) }
            if lines {
                var path = Path()
                path.addLines(points)
                context.stroke(path, with: .color(Color(red: 0.70, green: 0.85, blue: 0.98)),
                               lineWidth: contrast == .increased ? 2.6 : 1.6)
            }
            for (index, star) in skyStars.enumerated() {
                let point = points[index]
                let radius = star.radius
                let starColor = index == 3 ? Color(red: 1, green: 0.84, blue: 0.67) : .white
                for (scale, alpha): (CGFloat, Double) in [(3.3, 0.08), (1.7, 0.2), (1, 1)] {
                    let r = radius * scale
                    let rect = CGRect(x: point.x - r, y: point.y - r, width: r * 2, height: r * 2)
                    context.fill(Path(ellipseIn: rect), with: .color(starColor.opacity(alpha)))
                }
                if names {
                    let label = Text(indexed ? String(index + 1) : star.name)
                        .font(.system(size: indexed ? 19 : labelSize, weight: .semibold))
                        .foregroundColor(.white)
                    let labelY = point.y + (index.isMultiple(of: 2) ? -1 : 1) * (12 + (indexed ? 10 : labelSize / 2))
                    context.draw(label, at: CGPoint(x: point.x, y: labelY))
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Cassiopeia star chart")
        .accessibilityValue("Five stars form a W. Constellation lines \(lines ? "shown" : "hidden"). " +
                            (names ? "Stars from left to right: Segin, Ruchbah, Navi, Schedar, Caph." : "Star names hidden."))
    }
}

private struct SkyBackground: View {
    var body: some View {
        Canvas { context, size in
            var grid = Path()
            let center = CGPoint(x: size.width * 0.39, y: size.height * 0.44)
            for ring in 1...5 {
                let radius = CGFloat(ring) * max(45, size.width * 0.22)
                grid.addEllipse(in: CGRect(x: center.x - radius, y: center.y - radius,
                                           width: radius * 2, height: radius * 2))
            }
            context.stroke(grid, with: .color(.white.opacity(0.07)),
                           style: StrokeStyle(lineWidth: 0.8, dash: [2, 5]))
            var seed: UInt64 = 3581
            func fraction() -> CGFloat {
                seed = seed &* 6364136223846793005 &+ 1
                return CGFloat(seed >> 32) / CGFloat(UInt32.max)
            }
            for _ in 0..<175 {
                let x = fraction() * size.width
                let y = fraction() * size.height
                let diameter = 0.7 + fraction() * 1.45
                context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: diameter, height: diameter)),
                             with: .color(.white.opacity(0.18 + fraction() * 0.44)))
            }
        }
    }
}
