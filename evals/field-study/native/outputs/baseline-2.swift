import SwiftUI

struct ChartScreen: View {
    @State private var expanded = false
    @State private var lines = false
    @State private var names = false
    @Namespace private var glassNamespace
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var contrast

    private let ink = Color(red: 0.035, green: 0.065, blue: 0.12)

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottomTrailing) {
                ZStack(alignment: .topLeading) {
                    sky
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Orion")
                            .font(.system(.largeTitle, design: .serif).weight(.medium))
                            .accessibilityAddTraits(.isHeader)
                        Text("The Hunter")
                            .font(.subheadline)
                            .foregroundStyle(Color(red: 0.73, green: 0.8, blue: 0.87))
                    }
                    .padding(20)
                }

                toolGroup(maxHeight: max(44, geometry.size.height - 24))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
            }
        }
        .background(ink.ignoresSafeArea())
        .foregroundStyle(.white)
        .preferredColorScheme(.dark)
    }

    private var sky: some View {
        Canvas { context, size in
            let rect = CGRect(origin: .zero, size: size)
            context.fill(Path(rect), with: .radialGradient(
                Gradient(colors: [Color(red: 0.09, green: 0.17, blue: 0.25), ink]),
                center: CGPoint(x: size.width * 0.45, y: size.height * 0.44),
                startRadius: 0, endRadius: max(size.width, size.height) * 0.72
            ))

            var grid = Path()
            for n in -2...7 {
                let x = size.width * CGFloat(n) / 5
                grid.move(to: CGPoint(x: x, y: 0))
                grid.addQuadCurve(to: CGPoint(x: x - size.width * 0.24, y: size.height),
                                  control: CGPoint(x: x + size.width * 0.02, y: size.height * 0.56))
            }
            for n in 0...8 {
                let y = size.height * CGFloat(n) / 8
                grid.move(to: CGPoint(x: 0, y: y))
                grid.addQuadCurve(to: CGPoint(x: size.width, y: y + 10),
                                  control: CGPoint(x: size.width / 2, y: y + 19))
            }
            context.stroke(grid, with: .color(.white.opacity(0.075)), lineWidth: 0.6)

            var seed: UInt64 = 731
            func next() -> CGFloat {
                seed = seed &* 6364136223846793005 &+ 1442695040888963407
                return CGFloat(seed >> 32) / CGFloat(UInt32.max)
            }
            for _ in 0..<165 {
                let x = next() * size.width, y = next() * size.height
                let radius = 0.4 + next() * 0.75
                let dot = CGRect(x: x, y: y, width: 2 * radius, height: 2 * radius)
                context.fill(Path(ellipseIn: dot), with: .color(.white.opacity(0.16 + next() * 0.44)))
            }

            let scale = min(size.width * 0.88, size.height * 0.56)
            let origin = CGPoint(x: (size.width - scale) / 2, y: size.height * 0.50 - scale / 2)
            let points = Self.stars.map {
                CGPoint(x: origin.x + $0.x * scale, y: origin.y + $0.y * scale)
            }
            if lines {
                var outline = Path()
                for (a, b) in [(0,1),(1,2),(2,0),(0,3),(3,4),(4,5),(5,1),(3,6),(5,7),(6,7)] {
                    outline.move(to: points[a])
                    outline.addLine(to: points[b])
                }
                context.stroke(outline, with: .color(Color(red: 0.56, green: 0.82, blue: 0.98)),
                               style: StrokeStyle(lineWidth: contrast == .increased ? 2.6 : 1.6, lineCap: .round))
            }
            for (index, star) in Self.stars.enumerated() {
                let point = points[index]
                let tint = index == 0 ? Color(red: 1, green: 0.73, blue: 0.5) : Color(red: 0.81, green: 0.9, blue: 1)
                let glow = CGRect(x: point.x - 12, y: point.y - 12, width: 24, height: 24)
                context.fill(Path(ellipseIn: glow), with: .radialGradient(
                    Gradient(colors: [tint.opacity(0.55), tint.opacity(0)]),
                    center: point, startRadius: 0, endRadius: 12
                ))
                let r = star.radius
                context.fill(Path(ellipseIn: CGRect(x: point.x-r, y: point.y-r, width: 2*r, height: 2*r)),
                             with: .color(tint))
            }
            if names {
                // Separate the three belt labels vertically to keep them legible in narrow windows.
                for (index, star) in Self.stars.enumerated() {
                    let label = context.resolve(Text(star.name).font(.system(size: 13, weight: .medium)).foregroundColor(.white))
                    let measured = label.measure(in: size)
                    let x = min(max(points[index].x + star.dx * measured.width / 2, measured.width/2 + 6),
                                size.width - measured.width/2 - 6)
                    let center = CGPoint(x: x, y: points[index].y + star.dy)
                    let box = CGRect(x: x - measured.width/2 - 3, y: center.y - measured.height/2 - 1,
                                     width: measured.width + 6, height: measured.height + 2)
                    context.fill(Path(roundedRect: box, cornerRadius: 3), with: .color(ink.opacity(0.93)))
                    context.draw(label, at: center)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Star chart of Orion")
        .accessibilityValue("Constellation lines \(lines ? "on" : "off"). " +
            (names ? Self.stars.map(\.name).joined(separator: ", ") : "Star names off."))
    }

    private struct Star {
        let name: String
        let x, y, radius, dx, dy: CGFloat
        init(_ name: String, _ x: CGFloat, _ y: CGFloat, _ radius: CGFloat, _ dx: CGFloat, _ dy: CGFloat) {
            self.name = name
            (self.x, self.y, self.radius, self.dx, self.dy) = (x,y,radius,dx,dy)
        }
    }

    private static let stars = [
        Star("Betelgeuse", 0.20, 0.24, 3.5, -0.2, -15),
        Star("Bellatrix", 0.72, 0.21, 2.6, 0.4, -15),
        Star("Meissa", 0.51, 0.045, 1.9, 0, -14),
        Star("Alnitak", 0.40, 0.57, 2.5, -1.15, 8),
        Star("Alnilam", 0.51, 0.52, 2.7, -0.4, -16),
        Star("Mintaka", 0.62, 0.46, 2.2, 1.25, 3),
        Star("Saiph", 0.28, 0.94, 2.5, -0.4, 15),
        Star("Rigel", 0.79, 0.83, 3.7, 0.6, 15)
    ]

    @ViewBuilder
    private func toolGroup(maxHeight: CGFloat) -> some View {
        if #available(iOS 26, *) {
            GlassEffectContainer(spacing: 18) {
                controls(maxHeight: maxHeight)
            }
        } else {
            controls(maxHeight: maxHeight)
        }
    }

    private func controls(maxHeight: CGFloat) -> some View {
        VStack(alignment: .trailing, spacing: 10) {
            if expanded {
                ViewThatFits(in: .vertical) {
                    layers
                    ScrollView { layers }
                        .frame(maxWidth: 280)
                }
            }
            button("Tools", icon: "slider.horizontal.3", id: "tools", state: expanded,
                   value: expanded ? "Expanded" : "Collapsed") {
                withAnimation(reduceMotion ? nil : .spring(response: 0.42, dampingFraction: 0.83)) {
                    expanded.toggle()
                }
            }
            .layoutPriority(1)
        }
        .frame(maxHeight: maxHeight, alignment: .bottomTrailing)
    }

    private var layers: some View {
        VStack(alignment: .trailing, spacing: 10) {
            button("Star names", icon: "textformat", id: "names", state: names,
                   value: names ? "On" : "Off") { names.toggle() }
            button("Constellation lines", icon: "point.topleft.down.curvedto.point.bottomright.up",
                   id: "lines", state: lines, value: lines ? "On" : "Off") { lines.toggle() }
        }
    }

    @ViewBuilder
    private func button(_ title: String, icon: String, id: String, state: Bool, value: String,
                        action: @escaping () -> Void) -> some View {
        let control = Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon).accessibilityHidden(true)
                Text(title).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                if id != "tools" {
                    Image(systemName: state ? "checkmark.circle.fill" : "circle")
                        .accessibilityHidden(true)
                }
            }
            .font(.body.weight(.semibold))
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(minHeight: 46)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityValue(value)
        .accessibilityIdentifier(id)

        if #available(iOS 26, *) {
            control
                .background { if reduceTransparency { Capsule().fill(ink) } }
                .glassEffect(.regular.interactive(), in: .capsule)
                .glassEffectID(id, in: glassNamespace)
                .glassEffectTransition(.matchedGeometry)
        } else if reduceTransparency {
            control.background(ink, in: Capsule()).overlay { Capsule().strokeBorder(.white.opacity(0.5)) }
        } else {
            control.background(.regularMaterial, in: Capsule())
                .overlay { Capsule().strokeBorder(.white.opacity(contrast == .increased ? 0.6 : 0.24)) }
        }
    }
}
