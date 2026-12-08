import SwiftUI

struct ChartScreen: View {
    @State private var expanded = false
    @State private var lines = false
    @State private var names = false
    @Namespace private var toolsNamespace
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Northern sky")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                    Text("Cassiopeia")
                        .font(.system(.largeTitle, design: .serif).weight(.medium))
                        .accessibilityAddTraits(.isHeader)

                    StarPlate(lines: lines, names: names, numbered: typeSize.isAccessibilitySize)
                        .frame(maxWidth: 520)
                        .aspectRatio(1, contentMode: .fit)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)

                    if names && typeSize.isAccessibilitySize {
                        ForEach(Array(StarPlate.stars.enumerated()), id: \.offset) { index, star in
                            Text("\(index + 1). \(star.name)")
                                .font(.body)
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 16)
                .frame(maxWidth: 640)
                .frame(minHeight: max(0, proxy.size.height * 0.76))
                .frame(maxWidth: .infinity)
            }
            .safeAreaInset(edge: .bottom, alignment: .trailing, spacing: 0) {
                controlGroup(width: proxy.size.width).padding(.horizontal, 12).padding(.vertical, 8)
            }
        }
        .background {
            ZStack {
                RadialGradient(colors: [Color(red: 0.06, green: 0.14, blue: 0.23),
                                        Color(red: 0.015, green: 0.035, blue: 0.075)],
                               center: UnitPoint(x: 0.4, y: 0.43), startRadius: 8, endRadius: 520)
                Canvas { context, size in
                    for i in 0..<190 {
                        let x = (sin(Double(i * 73 + 7)) * 48731).magnitude
                        let y = (sin(Double(i * 19 + 3)) * 31457).magnitude
                        let d: CGFloat = i.isMultiple(of: 6) ? 1.5 : 1
                        let dot = CGRect(x: (x - floor(x)) * size.width, y: (y - floor(y)) * size.height,
                                         width: d, height: d)
                        context.fill(Path(ellipseIn: dot), with: .color(.white.opacity(i.isMultiple(of: 6) ? 0.49 : 0.25)))
                    }
                }
            }
            .ignoresSafeArea()
            .accessibilityHidden(true)
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder private func controlGroup(width: CGFloat) -> some View {
        let layout = width < 355 || typeSize >= .xxxLarge
            ? AnyLayout(VStackLayout(alignment: .trailing, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 10))
        if #available(iOS 26.0, *), !reduceTransparency {
            GlassEffectContainer(spacing: 20) { layout { members } }
        } else {
            layout { members }
        }
    }

    @ViewBuilder private var members: some View {
        if expanded {
            layer("Lines", label: "Constellation lines", id: "lines",
                  symbol: "point.topleft.down.curvedto.point.bottomright.up", binding: $lines)
            layer("Names", label: "Star names", id: "names", symbol: "textformat", binding: $names)
        }
        let title = expanded ? "Hide tools" : "Show tools"
        surface("tools") {
            Button {
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.32)) { expanded.toggle() }
            } label: {
                Label("Tools", systemImage: expanded ? "chevron.down" : "slider.horizontal.3")
                    .font(.body.weight(.medium))
                    .padding(.horizontal, 12)
                    .frame(minHeight: 48)
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(title)
            .accessibilityValue(expanded ? "Expanded" : "Collapsed")
            .accessibilityIdentifier("tools")
        }
    }

    private func layer(_ title: String, label: String, id: String, symbol: String,
                       binding: Binding<Bool>) -> some View {
        surface(id) {
            Toggle(isOn: binding) {
                Label(title, systemImage: binding.wrappedValue ? "checkmark.circle.fill" : symbol)
                    .font(.body.weight(.medium))
                    .padding(.horizontal, 12)
                    .frame(minHeight: 48)
                    .contentShape(Capsule())
            }
            .toggleStyle(.button)
            .buttonStyle(.plain)
            .accessibilityLabel(label)
            .accessibilityValue(binding.wrappedValue ? "On" : "Off")
            .accessibilityIdentifier(id)
        }
    }

    @ViewBuilder private func surface<V: View>(_ id: String, @ViewBuilder content: () -> V) -> some View {
        if #available(iOS 26.0, *), !reduceTransparency {
            content()
                .glassEffect(.regular.interactive(), in: Capsule())
                .glassEffectID(id, in: toolsNamespace)
                .glassEffectTransition(.matchedGeometry)
        } else {
            content().background(Color(uiColor: .secondarySystemBackground), in: Capsule())
                .overlay { Capsule().strokeBorder(.secondary, lineWidth: 1).allowsHitTesting(false) }
        }
    }
}

private struct StarPlate: View {
    struct Star {
        var name: String
        var x: CGFloat
        var y: CGFloat
        var radius: CGFloat
    }
    static let stars = [
        Star(name: "Caph", x: 0.13, y: 0.40, radius: 3.5),
        Star(name: "Schedar", x: 0.33, y: 0.63, radius: 4),
        Star(name: "Gamma Cas", x: 0.51, y: 0.42, radius: 3.8),
        Star(name: "Ruchbah", x: 0.68, y: 0.55, radius: 3.1),
        Star(name: "Segin", x: 0.85, y: 0.32, radius: 2.8)
    ]
    let lines: Bool
    let names: Bool
    let numbered: Bool
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        Canvas { context, size in
            let side = min(size.width, size.height)
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = side * 0.48
            let rect = CGRect(x: center.x - radius, y: center.y - radius, width: 2 * radius, height: 2 * radius)
            let grid = Color(red: 0.58, green: 0.75, blue: 0.86)
            context.stroke(Path(ellipseIn: rect), with: .color(grid.opacity(0.28)), lineWidth: 0.7)
            for tick in 0..<72 {
                let angle = CGFloat(tick) * .pi / 36
                let length: CGFloat = tick.isMultiple(of: 6) ? 8 : 3
                var path = Path()
                path.move(to: CGPoint(x: center.x + cos(angle) * (radius - length),
                                      y: center.y + sin(angle) * (radius - length)))
                path.addLine(to: CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius))
                context.stroke(path, with: .color(grid.opacity(0.4)), lineWidth: 0.8)
            }

            let points = Self.stars.map { CGPoint(x: center.x + ($0.x - 0.5) * side,
                                                   y: center.y + ($0.y - 0.5) * side) }
            if lines {
                var path = Path()
                path.addLines(points)
                context.stroke(path, with: .color(.cyan.opacity(contrast == .increased ? 1 : 0.78)),
                               lineWidth: contrast == .increased ? 2.6 : 1.7)
            }
            for (index, star) in Self.stars.enumerated() {
                let point = points[index]
                let r = star.radius
                let halo = CGRect(x: point.x - 3*r, y: point.y - 3*r, width: 6*r, height: 6*r)
                context.fill(Path(ellipseIn: halo), with: .radialGradient(
                    Gradient(colors: [.white.opacity(0.36), .white.opacity(0)]),
                    center: point, startRadius: r, endRadius: 3*r))
                context.fill(Path(ellipseIn: CGRect(x: point.x-r, y: point.y-r, width: 2*r, height: 2*r)),
                             with: .color(.white))
                if names {
                    let text = Text(numbered ? String(index + 1) : star.name)
                        .font(.caption.weight(.semibold)).foregroundColor(.white)
                    let below = index == 1 || index == 3
                    context.draw(text, at: CGPoint(x: point.x, y: point.y + (below ? 10 : -10)),
                                 anchor: below ? .top : .bottom)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Cassiopeia star chart. Five stars form a W.")
        .accessibilityValue([
            lines ? "Constellation lines shown" : "Constellation lines hidden",
            names ? "Star names shown: Caph, Schedar, Gamma Cassiopeiae, Ruchbah, Segin" : "Star names hidden"
        ].joined(separator: ". "))
    }
}
