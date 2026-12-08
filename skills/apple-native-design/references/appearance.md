# Materials, type, and artwork

## Decide what occupies each layer

Identify the content a person came to see and the controls used to move through it. A photo, note, or settings row belongs to the content layer. Use alignment, grouping, or a standard background to organize that layer. Reserve Liquid Glass for appropriate controls and navigation above content. Let a system bar supply its own surface and scroll-edge treatment. [Materials](https://developer.apple.com/design/human-interface-guidelines/materials) · [Meet Liquid Glass](https://developer.apple.com/videos/play/wwdc2025/219/)

For an existing app, build with the intended SDK and inspect the system toolbar against scrolling content. Look for a legacy opaque bar background, custom blur view, or tint overriding the system treatment. Remove the override locally and compare before adding any effect. If a custom floating action genuinely needs glass, check the platform availability of the system button style or glass API. Preserve a standard accessible button on earlier releases. Regular glass is the appropriate starting point for text controls. Clear glass warrants a rich background and a legibility check over its lightest frames. [Adopting Liquid Glass](https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass) · [Custom SwiftUI controls](https://developer.apple.com/documentation/swiftui/applying-liquid-glass-to-custom-views)

**Example.** On a photo viewer, leave the photo uninterrupted. Put Share in the system toolbar. Scroll from a dark night photo to a white sky and check the glyph in both cases. A persistent failure belongs to the toolbar's backing or foreground treatment. Tinting every photo would change the content the person is evaluating.

### A custom action on iOS

If a camera overlay already needs a standalone button, use the standard glass button style where available. Keep the action and accessible title identical on older systems. A toolbar item generally gets its platform treatment from the toolbar itself. This example assumes an SDK that includes the glass style and an iOS 16 or later deployment target. [Adoption guide](https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass)

```swift
import SwiftUI

struct CameraControlsButton: View {
    let openControls: () -> Void

    private var control: some View {
        Button(action: openControls) {
            Label("Camera controls", systemImage: "slider.horizontal.3")
        }
    }

    var body: some View {
        if #available(iOS 26.0, *) {
            control.buttonStyle(.glass)
        } else {
            control.buttonStyle(.borderedProminent)
        }
    }
}
```

## Express hierarchy with semantic roles

Use framework text styles for title, body, and supporting information. Keep the relative reading order when larger text pushes a trailing value below its label. A custom font needs scaling relative to the intended text style. Use semantic foreground and background colors so the system can resolve them across appearances. Pair color-coded states with a word or a recognizable shape. Test brand colors in dark and increased-contrast appearances. [Typography](https://developer.apple.com/design/human-interface-guidelines/typography) · [Color](https://developer.apple.com/design/human-interface-guidelines/color)

## Choose the artwork pipeline

| Need | Action |
| --- | --- |
| A familiar interface action | Look up an SF Symbol by meaning, verify its platform and release availability, and pair its weight and size with nearby text. Use a visible text label when the action would be ambiguous. Supply an accessible action name for an icon-only control. [SF Symbols](https://developer.apple.com/sf-symbols/) |
| An original app identity | Design a recognizable silhouette at small sizes. Separate foreground and background artwork so Icon Composer can apply lighting and treatments. Preview supported appearances and the actual target's mask. [App icons](https://developer.apple.com/design/human-interface-guidelines/app-icons) · [Icon Composer](https://developer.apple.com/icon-composer/) |
| A design handoff or layout comparison | Select the official Figma or Sketch kit for the platform and OS generation being designed. Use it to compare component structure and proportions. Obtain Apple files and their usage terms from the source. [Apple Design Resources](https://developer.apple.com/design/resources/) |

## Expand a tool group over a photograph

In the [runnable SwiftUI viewer](../examples/viewer/PhotoViewer.swift), the system toolbar owns the caption command. The floating disclosure, zoom and favorite buttons share a glass container on iOS 26+. Their state belongs to the viewer so collapsing the group keeps the selected zoom and favorite.

Place a contextual group in the coordinate space of the content it controls. For a map, plot, or photograph inside a larger screen, attach `overlay(alignment:)` to the sized drawing surface. Attaching it to the outer navigation or scrolling screen can leave the buttons floating over empty space after the content ends. Reserve an edge of the drawing surface for controls so an expanded group leaves important labels visible. Use a wrapping or vertical arrangement when width or Dynamic Type demands it. If even that would cover the subject, give controls their own adjacent row.

For example, in a vertical stack containing a heading, a chart and a legend, compose the chart as `plot.aspectRatio(1.4, contentMode: .fit).overlay(alignment: .bottomTrailing) { toolGroup.padding(8) }` before adding the legend. Choose a chart ratio and a control arrangement that fit this product. On compact widths allow the contents of the overlay to change axis without moving the whole group to the bottom of the screen.

When testing disclosure, compare the collapsed and expanded **screenshots** with the bounds of the visible subject. Then enable one option at a time and collapse the tools. Verify the content actually changes as well as the accessibility value. A passing button test can miss a disconnected overlay or a control that updates only its own icon.

1. Give each action a button and a stable semantic identity. Size the hit area, then apply `glassEffect` to that finished shape. Enable interactive glass on custom controls and keep an accessible action name as the visible symbol changes.
2. Put the sibling effects in one `GlassEffectContainer`. Its spacing controls how close the glass surfaces must be before they join. Compare it with the gap in the stack. Increase the container spacing if the surfaces should join sooner.
3. Associate each surface with its own `glassEffectID` in one namespace. Animate the group membership change. With Reduce Motion enabled, commit the same state directly. With Reduce Transparency enabled or on an older OS, present the same controls on opaque backgrounds.
4. On the target runtime, expand the group, change zoom, collapse, then reopen. Check the button's accessible action and the retained zoom. Repeat over the brightest part of the photo. Verify the spoken result with VoiceOver on the intended device.

Open [PhotoStudy.xcodeproj](../examples/viewer/PhotoStudy.xcodeproj) in Xcode with the iOS 26 SDK or newer. Select an iPhone simulator and run. Use Product → Test to exercise disclosure, zoom, favorite, Cancel and Save. [Apple's custom glass guidance](https://developer.apple.com/documentation/swiftui/applying-liquid-glass-to-custom-views)
