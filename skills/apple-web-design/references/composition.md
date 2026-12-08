# Reading the Apple Design page

The observations below come from measuring the rendered Apple Developer Design overview in Aside on 2026-12-08. Each implementation choice is an interpretation for a web project. Revisit the live page when reproducing a particular revision. [Apple Design](https://developer.apple.com/design/)

| Observed at 1280 and 390 CSS px | Decision for a new page |
| --- | --- |
| Resource entries occupied two columns at the wider width and one at the narrower width. Video entries went from three columns to one. | Give each collection a minimum readable item width based on its titles and media. Separate collections can collapse at different widths. Preserve source order. |
| The video section heading measured 40 px and 28 px respectively. Individual video titles remained 15 px at both widths. | Adapt display type more aggressively than labels. Start with the project's readable body size, then tune heading scale and line breaks using actual copy. |
| The wide video section occupied about 980 px. Its narrow counterpart began about 24 px from the edge. | Constrain the content column and let media deliberately exceed it when a detail benefits. Maintain shared alignment edges across headings, images, and actions. |

## Apply the hierarchy to the actual content

For a landing page about audio editing, a waveform with the selected region and its edit is evidence for a claim about precision. Give that view enough room to read. Follow it with details a visitor needs before trying the editor. For the editor itself, dedicate that same space to the timeline, track names, and transport controls. Give hero-scale type to the marketing heading and use compact labeled controls inside the tool.

Use the project's font first. For a system-native feel on the web, `system-ui, sans-serif` uses fonts installed on the visitor's device. Support long translations and user default font sizes through relative units. Source original product imagery or use assets the project can distribute. Apple supplies fonts, symbols, and design templates under their own terms. [Fonts](https://developer.apple.com/fonts/) · [Design resources](https://developer.apple.com/design/resources/)

## An adaptable collection

These values are a starting point for a collection of entries with a title, thumbnail, and short description. Keep intrinsic image dimensions or a deliberate aspect ratio so loading images preserve layout. If an image merely repeats the linked title, give the image empty alt text. If it demonstrates a capability, describe what the visual adds.

```css
.collection {
  width: min(64rem, 100%);
  margin-inline: auto;
  padding-inline: clamp(1rem, 4vw, 3rem);
  box-sizing: border-box;
}
.collection > ul {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(min(100%, 17rem), 1fr));
  gap: clamp(1rem, 3vw, 2rem);
  list-style: none;
  padding: 0;
}
.collection li {
  min-inline-size: 0;
  overflow-wrap: anywhere;
}
.collection img {
  max-inline-size: 100%;
  block-size: auto;
}
```

Check at the first width where a title wraps, at a narrow viewport with enlarged text, and with one item missing its image. Use the document's heading hierarchy for the title levels. If a full card is clickable, give it one clear destination and keep independent controls outside the link.

## Compare two pages for one photograph

Open the [overview](../examples/viewer/index.html) and follow **Open photo viewer** to the [workspace](../examples/viewer/viewer.html). Both pages use the same image, caption and mission credit. The overview gives the photograph and its title room to introduce the subject. The workspace moves the identifying text above the image and keeps zoom and favorite at hand in a disclosure. Browser Back returns to the introduction.

Try editing the caption at 320 CSS px, dismiss with Escape, and tab from the restored Edit button. Switch on reduced transparency and inspect the floating controls over the image. The demo keeps edits and favorites for the current page session. These choices illustrate a browser interpretation of Apple's visual hierarchy.
