import SwiftUI

struct ChartScreen: View {
    @State private var toolsOpen = false
    @State private var showsLines = false
    @State private var showsNames = false
    @Namespace private var glassNamespace

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiate
    @Environment(\.dynamicTypeSize) private var typeSize

    private let gold = Color(red: 0.97, green: 0.80, blue: 0.53)

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottomTrailing) {
                skyBackground
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Ursa Major")
                                .textCase(.uppercase)
                                .font(.caption.weight(.semibold))
                                .tracking(2.5)
                                .foregroundStyle(gold)
                            Text("The Big Dipper")
                                .font(.system(.largeTitle, design: .serif).weight(.medium))
                                .foregroundStyle(.white)
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 24)
                        .accessibilityElement(children: .combine)
                        .accessibilityAddTraits(.isHeader)

                        DipperMap(lines: showsLines, names: showsNames)
                            .frame(maxWidth: 680)
                            .frame(height: max(220, min(geometry.size.width * 1.02, geometry.size.height * 0.65)))
                            .frame(maxWidth: .infinity)
                            .padding(.top, min(46, geometry.size.height * 0.06))

                        if showsNames && typeSize.isAccessibilitySize {
                            Text(DipperMap.stars.map(\.name).joined(separator: " · "))
                                .font(.body)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 24)
                        }
                    }
                    .padding(.bottom, 90)
                }
                toolGroup
                    .padding(.horizontal, 16)
                    .padding(.bottom, 12)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var skyBackground: some View {
        ZStack {
            Color(red: 0.025, green: 0.045, blue: 0.085)
            RadialGradient(colors: [Color(red: 0.085, green: 0.16, blue: 0.23), .clear],
                           center: UnitPoint(x: 0.32, y: 0.45), startRadius: 0, endRadius: 470)
            Canvas { context, size in
                var seed: UInt64 = 83761
                func sample() -> CGFloat {
                    seed = seed &* 6364136223846793005 &+ 1
                    return CGFloat(seed >> 32) / CGFloat(UInt32.max)
                }
                for _ in 0..<170 {
                    let point = CGPoint(x: sample() * size.width, y: sample() * size.height)
                    let diameter = 0.7 + sample() * 1.4
                    let brightness = 0.15 + sample() * 0.35
                    let rect = CGRect(origin: point, size: CGSize(width: diameter, height: diameter))
                    context.fill(Path(ellipseIn: rect), with: .color(.white.opacity(brightness)))
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    @ViewBuilder private var toolGroup: some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: 16) { controls }
        } else {
            controls
        }
    }

    private var controls: some View {
        HStack(spacing: 8) {
            if toolsOpen {
                control("Lines", id: "lines", icon: "point.topleft.down.to.point.bottomright.curvepath",
                        selected: showsLines) { showsLines.toggle() }
                control("Names", id: "names", icon: "textformat",
                        selected: showsNames) { showsNames.toggle() }
            }
            control("Chart tools", id: "tools", icon: toolsOpen ? "xmark" : "slider.horizontal.3",
                    selected: nil) {
                withAnimation(reduceMotion ? nil : .spring(response: 0.4, dampingFraction: 0.82)) {
                    toolsOpen.toggle()
                }
            }
        }
    }

    private func control(_ title: String, id: String, icon: String, selected: Bool?,
                         action: @escaping () -> Void) -> some View {
        let button = Button(action: action) {
            HStack(spacing: 5) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: icon)
                        .font(.system(size: 19, weight: .semibold))
                        .frame(width: 26, height: 26)
                    if selected == true {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 12, weight: .bold))
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(.black, .white)
                            .offset(x: 5, y: -4)
                    }
                }
                if selected != nil && !typeSize.isAccessibilitySize {
                    Text(title).font(.subheadline.weight(.semibold))
                }
            }
            .foregroundStyle(selected == true && !differentiate ? gold : .white)
            .padding(.horizontal, selected == nil || typeSize.isAccessibilitySize ? 11 : 12)
            .frame(minHeight: 48)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(title))
        .accessibilityValue(Text(selected.map { $0 ? "On" : "Off" } ?? (toolsOpen ? "Expanded" : "Collapsed")))
        .accessibilityAddTraits(selected == true ? .isSelected : [])
        .accessibilityIdentifier(id)
        .accessibilityShowsLargeContentViewer { Label(title, systemImage: icon) }

        return Group {
            if #available(iOS 26.0, *) {
                button
                    .glassEffect(.regular.interactive(), in: Capsule())
                    .glassEffectID(id, in: glassNamespace)
                    .glassEffectTransition(.matchedGeometry)
            } else {
                button
                    .background {
                        if reduceTransparency {
                            Capsule().fill(Color(red: 0.14, green: 0.20, blue: 0.26))
                        } else {
                            Capsule().fill(.regularMaterial)
                        }
                    }
                    .overlay { Capsule().strokeBorder(.white.opacity(0.25)) }
            }
        }
    }
}

private struct DipperMap: View {
    struct Star {
        let name: String
        let x: CGFloat
        let y: CGFloat
        let radius: CGFloat
        let labelBelow: Bool
    }

    static let stars = [
        Star(name: "Alkaid", x: 0.105, y: 0.49, radius: 2.6, labelBelow: true),
        Star(name: "Mizar", x: 0.225, y: 0.36, radius: 2.9, labelBelow: false),
        Star(name: "Alioth", x: 0.37, y: 0.395, radius: 3.2, labelBelow: false),
        Star(name: "Megrez", x: 0.515, y: 0.49, radius: 2.1, labelBelow: false),
        Star(name: "Phecda", x: 0.545, y: 0.655, radius: 2.6, labelBelow: true),
        Star(name: "Merak", x: 0.755, y: 0.69, radius: 2.7, labelBelow: true),
        Star(name: "Dubhe", x: 0.855, y: 0.49, radius: 3.2, labelBelow: false)
    ]

    let lines: Bool
    let names: Bool
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let scale = min(size.width, size.height)
            let radius = scale * 0.445
            let grid = Color(red: 0.52, green: 0.70, blue: 0.77)
            for ratio in [0.62, 1.0] {
                let r = radius * ratio
                let rect = CGRect(x: center.x-r, y: center.y-r, width: 2*r, height: 2*r)
                context.stroke(Path(ellipseIn: rect), with: .color(grid.opacity(0.19)), lineWidth: 0.7)
            }
            for tick in 0..<72 {
                let angle = Double(tick) * .pi / 36
                let length: CGFloat = tick.isMultiple(of: 6) ? 6 : 2.5
                var mark = Path()
                mark.move(to: CGPoint(x: center.x + cos(angle)*radius, y: center.y + sin(angle)*radius))
                mark.addLine(to: CGPoint(x: center.x + cos(angle)*(radius-length),
                                         y: center.y + sin(angle)*(radius-length)))
                context.stroke(mark, with: .color(grid.opacity(0.5)), lineWidth: 0.75)
            }
            context.draw(Text("N").font(.caption2.bold()).foregroundColor(grid),
                         at: CGPoint(x: center.x, y: center.y-radius-9))
            let points = Self.stars.map {
                CGPoint(x: center.x + ($0.x-0.5)*scale, y: center.y + ($0.y-0.5)*scale)
            }
            if lines {
                var path = Path()
                path.move(to: points[0])
                for index in [1, 2, 3, 4, 5, 6, 3] { path.addLine(to: points[index]) }
                context.stroke(path, with: .color(Color(red: 0.70, green: 0.86, blue: 0.96)),
                               style: StrokeStyle(lineWidth: contrast == .increased ? 2.5 : 1.6, lineJoin: .round))
            }
            for (index, star) in Self.stars.enumerated() {
                let point = points[index]
                let warm = index == 6
                let color = warm ? Color(red: 1, green: 0.85, blue: 0.66) : Color.white
                for (factor, opacity) in [(4.0, 0.055), (2.2, 0.12), (1.0, 1.0)] {
                    let r = star.radius * factor
                    let rect = CGRect(x: point.x-r, y: point.y-r, width: 2*r, height: 2*r)
                    context.fill(Path(ellipseIn: rect), with: .color(color.opacity(opacity)))
                }
                if names {
                    let label = Text(verbatim: star.name)
                        .font(.system(size: 12, weight: .semibold)).foregroundColor(.white)
                    context.draw(label, at: CGPoint(x: point.x, y: point.y + (star.labelBelow ? 17 : -17)))
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Big Dipper star chart")
        .accessibilityValue(Text((lines ? "Constellation lines visible. " : "Constellation lines hidden. ")
                                + (names ? Self.stars.map(\.name).joined(separator: ", ") : "Star names hidden.")))
    }
}
