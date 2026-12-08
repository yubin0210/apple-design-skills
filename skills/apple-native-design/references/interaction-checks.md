# Accessibility and interaction checks

Choose the probes that can change the outcome of the task under review.

| If the change affects… | Exercise the task | Look for |
| --- | --- | --- |
| Text or row layout | On iPhone, use the largest accessibility text size and a long localized string. Include a right-to-left locale when directional layout changed. | The identifying text, value, and action remain visible or reachable. A vertical arrangement can recover width. Use leading/trailing layout for reading direction. [Typography](https://developer.apple.com/design/human-interface-guidelines/typography) · [Layout](https://developer.apple.com/design/human-interface-guidelines/layout) |
| An icon or custom gesture | Follow the primary path with VoiceOver. On supported devices, repeat using the keyboard. Inspect the accessibility tree if available. | The element has one useful name, the right trait, and its current state. Focus order follows the task. No swipe-only action strands the user. [VoiceOver](https://developer.apple.com/design/human-interface-guidelines/voiceover) |
| A compact control | Inspect the tappable bounds separately from the visible glyph. Try adjacent actions with a finger. | The HIG lists a default 44 × 44 pt control size on iOS and iPadOS. Use the platform's own table for other targets. Increase the interactive region without overlapping a neighbor. [Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility) |
| Motion, opacity, or status | Try Reduce Motion, Reduce Transparency, and relevant contrast settings. Trigger a state change with each. | A person can still tell where navigation ended or whether an operation succeeded. Text or a persistent state indicator can carry information previously conveyed by movement or hue. [Motion](https://developer.apple.com/design/human-interface-guidelines/motion) · [Color](https://developer.apple.com/design/human-interface-guidelines/color) |
| A sheet with unsaved work | Edit, cancel, reopen, then edit and try interactive dismissal. Finally save and reopen. | Cancel restores the original value. The selected discard or draft-preservation behavior covers every exit. A successful save reaches the underlying record once. [Sheets](https://developer.apple.com/design/human-interface-guidelines/sheets) |

## Example repair for a SwiftUI settings row

A row with a fixed-height label and a tappable checkmark forces the app to maintain its own hit area, spoken state, and tap behavior. For a Boolean preference, bind the existing model to one system toggle. The visible title supplies its accessible name.

```swift
import SwiftUI

struct SyncPreferences: View {
    @Binding var syncOverCellular: Bool

    var body: some View {
        Form {
            Toggle("Sync over cellular", isOn: $syncOverCellular)
        }
        .navigationTitle("Sync")
    }
}
```

Open the form inside its existing navigation container. Toggle once, navigate back, and return. Verify the value against the app's storage policy. With VoiceOver, the label and switch state should be available together. A source inspection or successful build alone cannot establish the spoken result. [Accessibility Inspector](https://developer.apple.com/documentation/accessibility/accessibility-inspector)

## Review example: an iPad editing sheet

Illustrative finding from a view that creates its edit draft inside the regular-width branch:

> In the collection screen, opening a sheet copies the title into state owned by the two-column view. Narrow the window with an unsaved draft: removing that branch also removes its sheet and edit session. Move the draft and sheet presenter to the parent that survives both widths. Reopen the editor, change the title, resize in both directions, then Cancel and confirm the original title. Repeat with Save and verify one update.

Tie a review finding to the actual owning view or file. If resizing has only been reasoned about from the code, give these steps as a proposed reproduction and mark the result as untested.
