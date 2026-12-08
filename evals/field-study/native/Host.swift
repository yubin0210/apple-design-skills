import SwiftUI

@main
struct TrialApp: App {
    private let stress = ProcessInfo.processInfo.arguments.contains("stress-layout")

    var body: some Scene {
        WindowGroup {
            if stress {
                ChartScreen()
                    .environment(\.dynamicTypeSize, .accessibility5)
                    .frame(width: 320)
            } else if ProcessInfo.processInfo.arguments.contains("read-system-preferences") {
                ChartScreen().overlay(alignment: .topLeading) { PreferenceReadout() }
            } else {
                ChartScreen()
            }
        }
    }
}


private struct PreferenceReadout: View {
    @Environment(\.accessibilityReduceMotion) private var motion
    @Environment(\.accessibilityReduceTransparency) private var transparency

    var body: some View {
        Text("motion=\(String(motion)) transparency=\(String(transparency))")
            .font(.caption2)
            .accessibilityIdentifier("system-preferences")
            .allowsHitTesting(false)
    }
}
