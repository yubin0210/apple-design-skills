import SwiftUI

struct ChartScreen: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.dynamicTypeSize) private var textSize
    @Namespace private var toolNamespace
    @State private var expanded = false
    @State private var lines = false
    @State private var names = false

    var body: some View {
        GeometryReader { window in
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Cassiopeia")
                        .font(.largeTitle.weight(.semibold))
                        .accessibilityAddTraits(.isHeader)
                    Text("Five bright stars trace a W in the northern sky.")
                        .font(.body)
                        .foregroundStyle(.secondary)

                    sky
                        .frame(height: max(290, window.size.height * 0.71))
                        .clipShape(RoundedRectangle(cornerRadius: 25, style: .continuous))
                        .overlay(alignment: .bottomTrailing) {
                            floatingTools.padding(12)
                        }
                        .padding(.top, 12)

                    if names && textSize.isAccessibilitySize {
                        Text(Self.stars.map(\.name).joined(separator: ", "))
                            .font(.body)
                    }
                }
                .frame(maxWidth: 700, alignment: .leading)
                .padding(16)
                .frame(maxWidth: .infinity)
            }
        }
        .background(Color(red: 0.026, green: 0.042, blue: 0.076).ignoresSafeArea())
        .preferredColorScheme(.dark)
    }

    private struct Star {
        let name: String
        let x: CGFloat
        let y: CGFloat
        let radius: CGFloat
    }

    private static let stars = [
        Star(name: "Segin", x: 0.11, y: 0.30, radius: 2.6),
        Star(name: "Ruchbah", x: 0.30, y: 0.53, radius: 3.2),
        Star(name: "Navi", x: 0.49, y: 0.34, radius: 3.7),
        Star(name: "Schedar", x: 0.68, y: 0.59, radius: 4),
        Star(name: "Caph", x: 0.89, y: 0.37, radius: 3.5)
    ]

    private var sky: some View {
        Canvas { context, size in
            let bounds = CGRect(origin: .zero, size: size)
            context.fill(Path(bounds), with: .radialGradient(
                Gradient(colors: [Color(red: 0.12, green: 0.20, blue: 0.33),
                                  Color(red: 0.045, green: 0.068, blue: 0.13)]),
                center: CGPoint(x: size.width * 0.38, y: size.height * 0.44),
                startRadius: 0, endRadius: max(size.width, size.height) * 0.74))

            // An unchanging background keeps attention on the selected layers.
            for i in 0..<160 {
                let x = CGFloat((i * 379 + i * i * 7 + 29) % 997) / 997 * size.width
                let y = CGFloat((i * 523 + i * i * 13 + 71) % 991) / 991 * size.height
                let r: CGFloat = i.isMultiple(of: 7) ? 1.1 : 0.65
                context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: r * 2, height: r * 2)),
                             with: .color(.white.opacity(i.isMultiple(of: 3) ? 0.58 : 0.29)))
            }

            let fieldHeight = min(size.height - 62, size.width * 1.12)
            let top = (size.height - 58 - fieldHeight) * 0.5
            let points = Self.stars.map { CGPoint(x: $0.x * size.width, y: top + $0.y * fieldHeight) }
            if lines {
                var path = Path()
                path.addLines(points)
                context.stroke(path, with: .color(Color(red: 0.63, green: 0.84, blue: 1)),
                               style: StrokeStyle(lineWidth: 2, lineJoin: .round))
            }
            for (index, star) in Self.stars.enumerated() {
                let p = points[index]
                let r = star.radius
                let core = CGRect(x: p.x - r, y: p.y - r, width: 2 * r, height: 2 * r)
                let halo = core.insetBy(dx: -8, dy: -8)
                context.fill(Path(ellipseIn: halo), with: .radialGradient(
                    Gradient(colors: [.white.opacity(0.45), .clear]), center: p,
                    startRadius: r * 0.45, endRadius: halo.width / 2))
                context.fill(Path(ellipseIn: core), with: .color(.white))
                if names {
                    let label = Text(verbatim: star.name).font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white)
                    context.draw(label, at: CGPoint(x: p.x, y: p.y + (index.isMultiple(of: 2) ? -20 : 20)))
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Cassiopeia star chart")
        .accessibilityValue("Constellation lines \(lines ? "on" : "off"). Star names \(names ? Self.stars.map(\.name).joined(separator: ", ") : "off").")
        .accessibilityIdentifier("chart")
    }

    @ViewBuilder private var floatingTools: some View {
        if #available(iOS 26, *), !reduceTransparency {
            GlassEffectContainer(spacing: 18) { toolRow }
        } else {
            toolRow
        }
    }

    private var toolRow: some View {
        HStack(spacing: 8) {
            if expanded {
                layer("lines", title: "Constellation lines", symbol: "point.topleft.down.to.point.bottomright.curvepath",
                      enabled: $lines)
                layer("names", title: "Star names", symbol: "textformat", enabled: $names)
            }
            Button {
                if reduceMotion { expanded.toggle() }
                else { withAnimation(.easeInOut(duration: 0.3)) { expanded.toggle() } }
            } label: {
                Image(systemName: expanded ? "xmark" : "slider.horizontal.3")
                    .font(.system(size: 20, weight: .medium))
                    .frame(width: 48, height: 48)
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .modifier(Surface(id: "tools", namespace: toolNamespace, opaque: reduceTransparency))
            .accessibilityLabel(expanded ? "Hide tools" : "Show tools")
            .accessibilityValue(expanded ? "Expanded" : "Collapsed")
            .accessibilityIdentifier("tools")
        }
    }

    private func layer(_ id: String, title: String, symbol: String, enabled: Binding<Bool>) -> some View {
        Toggle(isOn: enabled) {
            Image(systemName: symbol)
                .font(.system(size: 19, weight: .medium))
                .overlay(alignment: .bottomTrailing) {
                    if enabled.wrappedValue {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 13, weight: .bold))
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(.black, .white)
                            .offset(x: 8, y: 7)
                    }
                }
                .frame(width: 48, height: 48)
                .contentShape(Circle())
        }
        .toggleStyle(.button)
        .buttonStyle(.plain)
        .modifier(Surface(id: id, namespace: toolNamespace, opaque: reduceTransparency))
        .accessibilityLabel(Text(title))
        .accessibilityValue(enabled.wrappedValue ? "On" : "Off")
        .accessibilityIdentifier(id)
    }

    private struct Surface: ViewModifier {
        let id: String
        let namespace: Namespace.ID
        let opaque: Bool

        @ViewBuilder func body(content: Content) -> some View {
            if #available(iOS 26, *), !opaque {
                content
                    .glassEffect(.regular.interactive(), in: Circle())
                    .glassEffectID(id, in: namespace)
                    .glassEffectTransition(.matchedGeometry)
            } else {
                content
                    .background(Color(uiColor: .secondarySystemBackground), in: Circle())
                    .overlay { Circle().strokeBorder(.white.opacity(0.40), lineWidth: 1).allowsHitTesting(false) }
            }
        }
    }
}
