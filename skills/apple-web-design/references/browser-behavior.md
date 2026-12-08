# Browser controls and verification

## Map intent to browser behavior

| Intent | Implementation | Interaction probe |
| --- | --- | --- |
| Open a destination | Use an anchor with a real href. Give a router link the same behavior, including history. Mark the current page with `aria-current="page"` when appropriate. | Open in a new tab and return with browser Back. Check the destination, selected item, and scroll position where the task expects continuity. |
| Toggle a preference | Associate a checkbox with a visible label. Style its surrounding row and keep the input operable. Persist the underlying value as the product requires. | Click the label, then focus the input and press Space. Inspect its accessible name and checked state. |
| Edit in a modal sheet | Use a labeled native `dialog` opened with `showModal()` or the project's accessible dialog primitive. Choose initial focus, support Escape, and restore focus to the invoker or a logical successor. Coordinate dismissal with unsaved edits. | Tab and Shift+Tab stay in the modal. Escape and Cancel follow the same draft policy. Focus returns somewhere usable. [WAI dialog pattern](https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/) |
| Disclose a navigation group | Use a button with an accessible name and synchronized expanded state. Keep ordinary site navigation as links. | Open and close with a keyboard. Closed content leaves the tab order. Focus remains visible at narrow widths. |

### Contextual tools over a chart or image

Attach the controls to the chart's positioned container. Expand the group with a native button and expose its state with `aria-expanded`. Keep independent layer settings in checkboxes or pressed buttons so hiding the group preserves them. For a transient floating panel, let Escape from the opener or its controls collapse it and focus the opener. Scope the key handler to that group so it does not consume Escape from a dialog or another widget.

Test the open panel at 320 CSS px with a 200% root font size as a combined stress case. If a switch protrudes, inspect its row: use a shrinkable label track (for example `minmax(0, 1fr) auto`), allow the label to wrap, and cap the panel width to its containing surface. Check both horizontal overflow and the control's clickable rectangle; clipping can hide a layout failure.

Inspect the actual graphic after each toggle with the group closed. A control can report “on” even if the drawing never changed. For an information-bearing chart, give the graphic a meaningful accessible description or a nearby text alternative for its data. Check the canvas or SVG surface over a bright area with zoomed text and reduced transparency; keep labels reachable when the controls reflow.

## Translucency that survives real content

Apple's native material guidance puts controls in a distinct layer above content. In a browser, give a sticky bar a solid readable background first. Consider a translucent enhancement when seeing content move beneath the bar actually helps orientation. The following CSS is a web adaptation. Match tokens to the product and verify the foreground over the brightest and darkest items in the scroll path. [Apple materials](https://developer.apple.com/design/human-interface-guidelines/materials)

```css
.site-bar {
  position: sticky;
  inset-block-start: 0;
  z-index: 1;
  color: CanvasText;
  background: Canvas;
}
@supports (backdrop-filter: blur(1rem)) {
  @media (prefers-reduced-transparency: no-preference) and (forced-colors: none) {
    .site-bar {
      background: color-mix(in srgb, Canvas 94%, transparent);
      backdrop-filter: blur(1rem);
    }
  }
}
```

Set the document's supported color schemes when the project has light and dark themes. Browsers that lack the media feature use the solid declaration. Account for a sticky bar in anchor scrolling, and tab through the page to check that it never covers the focused control. [Reduced transparency](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/At-rules/@media/prefers-reduced-transparency)

## Test what the visual treatment might break

- **Readability.** Measure body text over the actual rendered background, including scrolled and dark states. WCAG AA generally calls for 4.5:1 for normal text and 3:1 for large text. Keep a visible focus indicator, and communicate errors with text as well as color. [Contrast minimum](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html)
- **Reflow.** For a vertically scrolling page, try 320 CSS px width or 400% zoom from 1280 CSS px. Reading and operating ordinary content should require scrolling in one dimension. Keep genuinely two-dimensional content, such as a large data table, scrollable within its own region. [Reflow](https://www.w3.org/WAI/WCAG22/Understanding/reflow.html)
- **Pointer targets.** Inspect the clickable rectangle around an icon. WCAG 2.2 AA uses 24 × 24 CSS px with specific exceptions, including spacing. Allow more room for frequently tapped actions when the layout permits. Native control sizes are expressed in points and have their own platform guidance. [Target size](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html)
- **Motion.** Start with content visible and usable. Enable decorative parallax or scroll reveals only when the user allows motion. With reduced motion enabled or an animation interrupted, confirm all content, controls, and final states remain available. [Reduced motion](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/At-rules/@media/prefers-reduced-motion)

## Review example: a caption editor

Illustrative review of a viewer that writes through to the caption on every keystroke:

> In the editor's input handler, typing replaces the visible caption immediately. Open Edit, change the title, press Escape, then reopen it: the canceled title is now the starting value. Keep the draft inside the form and update the photo on Save. Try Escape, the visible Cancel button, and Save in separate runs. After each dismissal, Tab should continue from the Edit control.

When reviewing a translucent toolbar, capture the state in which a problem occurs (for example, over a white cloud in light appearance). Test the same action with reduced transparency. Keep the control usable on browsers that ignore the preference query by starting from an opaque surface.
