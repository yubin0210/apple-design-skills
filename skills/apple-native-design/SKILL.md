---
name: apple-native-design
description: Design, implement, or review native Apple app interfaces using the Human Interface Guidelines. Use for native screen design and interaction in Apple app projects, including platform navigation, adaptive layout, system controls, accessibility, Liquid Glass adoption, and app icon or SF Symbol choices in SwiftUI, UIKit, or AppKit.
---

# Apple native design

Start from the task someone opens this screen to finish. Inspect its entry point and the next screen or dismissal path. Read the deployment targets, UI framework, surrounding components, and existing state ownership before proposing a new view. For a review, preserve the code and lead with findings unless the user also requests fixes.

## Choose the interaction

| If the person needs to… | Start here | Check at the boundary |
| --- | --- | --- |
| Switch between peer destinations | Stable, labeled tabs on compact layouts or a sidebar where space permits | Returning to a destination should recover the expected place. Keep empty destinations reachable with an explanation. |
| Open an item inside a collection | Push a detail on compact widths. Use a list and detail in columns when seeing both helps the task. | Resize while an item is open. Keep the same item selected and make the way back clear. |
| Change one independent setting | Use a labeled system toggle bound to the actual setting. | The whole control has a name and reports the current value. A failed save leaves a recoverable state. |
| Complete a short, interruptible task | Present a sheet. Decide whether changes are immediate or committed together. | For an explicit Save flow, edit a draft. Cancel and interactive dismissal must respect the same data-loss policy. |
| Run a command on the current content | Use a labeled button or toolbar action, with secondary commands in a menu if space runs out. | Keep frequent commands discoverable. Give a swipe or other custom gesture a visible or accessible equivalent. |

Match the existing framework. In SwiftUI these choices often map to `TabView`, `NavigationStack`, `NavigationSplitView`, `Toggle`, and `sheet`. UIKit and AppKit have their own navigation, split-view and presentation controllers. Choose APIs supported by the target. A design refresh alone is insufficient reason to raise the deployment floor. [Tab bars](https://developer.apple.com/design/human-interface-guidelines/tab-bars) · [Split views](https://developer.apple.com/design/human-interface-guidelines/split-views) · [Sheets](https://developer.apple.com/design/human-interface-guidelines/sheets) · [Toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars)

## Follow the design question

When a request asks for tools *over* a map, plot or photo, identify the view that actually draws it. Apply the group's overlay to that view after its size is known. A root-level overlay or bottom safe-area inset may put the group far below the subject. On an ordinary phone, check that the disclosure sits inside the visible drawing frame when open and closed; then test the largest text layout separately.

For a chart, map, or photo with expanding tools, open the [working SwiftUI viewer](examples/viewer/PhotoViewer.swift) alongside the [glass implementation notes](references/appearance.md#expand-a-tool-group-over-a-photograph).

- For device, input, window size, or selection behavior, read [Platform and layout decisions](references/platforms.md).
- For visual hierarchy, glass, app icons, or SF Symbols, read [Materials, type, and artwork](references/appearance.md).
- For an inaccessible control, a form, or a review before shipping, read [Accessibility and interaction checks](references/interaction-checks.md). It includes a SwiftUI repair and ways to verify it.

For implementation, exercise the changed path through the app's normal entry point and one relevant stress case. For reviews, identify the screen or code location, the user action that fails, its consequence, and the smallest repair. Distinguish observed behavior from an issue inferred from source. Describe exactly what ran and identify device or assistive-technology checks that still need a human.

Apple publishes revisions in [Design updates](https://developer.apple.com/design/whats-new/). Consult the specific HIG article and the SDK declaration when a recommendation depends on platform or release.
