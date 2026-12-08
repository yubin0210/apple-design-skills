import SwiftUI

struct ChartScreen: View {
    @State private var expanded = false
    @State private var lines = false
    @State private var names = false
    @Namespace private var group
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.dynamicTypeSize) private var typeSize

    private let night = Color(red: 0.025, green: 0.043, blue: 0.085)

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Northern sky")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(Color(red: 0.67, green: 0.79, blue: 0.94))
                        Text("Cassiopeia")
                            .font(.largeTitle.weight(.semibold))
                            .accessibilityAddTraits(.isHeader)
                    }

                    StarField(lines: lines, names: names)
                        .frame(height: min(650, max(245, proxy.size.height * 0.67)))
                        .clipShape(RoundedRectangle(cornerRadius: 22))
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("Cassiopeia star chart")
                        .accessibilityValue("\(lines ? "Constellation lines on." : "Constellation lines off.") \(names ? "Stars from left to right: Caph, Schedar, Navi, Ruchbah, Segin." : "Star names off.")")
                        .overlay(alignment: .bottomTrailing) {
                            toolGroup.padding(12)
                        }

                    Text("Five bright stars trace a W across the northern sky.")
                        .font(.body)
                        .foregroundStyle(Color(white: 0.85))
                        .fixedSize(horizontal: false, vertical: true)
                    if typeSize.isAccessibilitySize && names {
                        Text("From left to right: Caph, Schedar, Navi, Ruchbah, Segin.")
                            .font(.body)
                    }
                }
                .frame(maxWidth: 640, alignment: .leading)
                .padding(16)
                .frame(maxWidth: .infinity)
            }
        }
        .foregroundStyle(.white)
        .background(night.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }

    @ViewBuilder private var toolGroup: some View {
        if #available(iOS 26, *), !reduceTransparency {
            GlassEffectContainer(spacing: 16) { controls }
        } else {
            controls
        }
    }

    private var controls: some View {
        HStack(spacing: 8) {
            if expanded {
                layerToggle("Constellation lines", id: "lines", symbol: "point.topleft.down.curvedto.point.bottomright.up", enabled: $lines)
                layerToggle("Star names", id: "names", symbol: "textformat", enabled: $names)
            }
            surface("tools", control: Button {
                if reduceMotion {
                    expanded.toggle()
                } else {
                    withAnimation(.easeInOut(duration: 0.32)) { expanded.toggle() }
                }
            } label: {
                glyph(expanded ? "xmark" : "slider.horizontal.3", marked: false)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(expanded ? "Hide tools" : "Show tools")
            .accessibilityIdentifier("tools"))
        }
    }

    private func layerToggle(_ label: String, id: String, symbol: String, enabled: Binding<Bool>) -> some View {
        surface(id, control: Toggle(isOn: enabled) {
            glyph(symbol, marked: enabled.wrappedValue)
        }
        .toggleStyle(.button)
        .buttonStyle(.plain)
        .accessibilityLabel(Text(label))
        .accessibilityValue(enabled.wrappedValue ? "On" : "Off")
        .accessibilityIdentifier(id))
    }

    private func glyph(_ symbol: String, marked: Bool) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 20, weight: .semibold))
            .frame(width: 50, height: 50)
            .overlay(alignment: .bottomTrailing) {
                if marked {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 13, weight: .bold))
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(night, .white)
                        .padding(4)
                }
            }
            .contentShape(Circle())
    }

    @ViewBuilder private func surface<C: View>(_ id: String, control: C) -> some View {
        if #available(iOS 26, *), !reduceTransparency {
            control
                .glassEffect(.regular.interactive(), in: Circle())
                .glassEffectID(id, in: group)
                .glassEffectTransition(.matchedGeometry)
        } else {
            control
                .background(Color(red: 0.14, green: 0.19, blue: 0.28), in: Circle())
                .overlay { Circle().strokeBorder(.white.opacity(0.45)) }
        }
    }
}

private struct StarField: View {
    let lines: Bool
    let names: Bool
    @Environment(\.colorSchemeContrast) private var contrast

    private struct Star {
        let name: String
        let x: CGFloat
        let y: CGFloat
        let radius: CGFloat
    }

    private let stars = [
        Star(name: "Caph", x: 0.115, y: 0.28, radius: 3.2),
        Star(name: "Schedar", x: 0.29, y: 0.50, radius: 3.6),
        Star(name: "Navi", x: 0.48, y: 0.34, radius: 3.5),
        Star(name: "Ruchbah", x: 0.66, y: 0.44, radius: 2.9),
        Star(name: "Segin", x: 0.875, y: 0.18, radius: 2.6)
    ]

    var body: some View {
        Canvas { context, size in
            let rect = CGRect(origin: .zero, size: size)
            let center = CGPoint(x: size.width * 0.45, y: size.height * 0.4)
            context.fill(Path(rect), with: .radialGradient(
                Gradient(colors: [Color(red: 0.12, green: 0.21, blue: 0.33),
                                  Color(red: 0.042, green: 0.08, blue: 0.15)]),
                center: center, startRadius: 0, endRadius: max(size.width, size.height) * 0.75))

            let pole = CGPoint(x: -size.width * 0.25, y: -size.height * 0.28)
            for index in 1...9 {
                let r = CGFloat(index) * size.width * 0.21
                let ring = CGRect(x: pole.x - r, y: pole.y - r, width: 2*r, height: 2*r)
                context.stroke(Path(ellipseIn: ring), with: .color(.white.opacity(0.09)), lineWidth: 0.7)
            }

            var seed: UInt32 = 8712
            func fraction() -> CGFloat {
                seed = seed &* 1664525 &+ 1013904223
                return CGFloat(seed) / CGFloat(UInt32.max)
            }
            for _ in 0..<135 {
                let p = CGPoint(x: fraction() * size.width, y: fraction() * size.height)
                let radius = 0.45 + fraction() * 0.8
                let opacity = 0.25 + fraction() * 0.50
                context.fill(dot(p, radius), with: .color(.white.opacity(opacity)))
            }

            let points = stars.map { CGPoint(x: $0.x * size.width, y: $0.y * size.height) }
            if lines {
                var path = Path()
                path.addLines(points)
                context.stroke(path, with: .color(Color(red: 0.65, green: 0.84, blue: 1)),
                               lineWidth: contrast == .increased ? 3 : 1.8)
            }

            for (index, star) in stars.enumerated() {
                let p = points[index]
                let glow = star.radius * 4.2
                context.fill(dot(p, glow), with: .radialGradient(
                    Gradient(colors: [.white.opacity(0.50), .white.opacity(0)]),
                    center: p, startRadius: 0, endRadius: glow))
                context.fill(dot(p, star.radius), with: .color(.white))
                if names {
                    let label = Text(star.name).font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
                    context.draw(label, at: CGPoint(x: p.x, y: p.y + (index.isMultiple(of: 2) ? -18 : 18)))
                }
            }
        }
    }

    private func dot(_ center: CGPoint, _ radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: 2*radius, height: 2*radius))
    }
}
