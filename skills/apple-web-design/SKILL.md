---
name: apple-web-design
description: Design, implement, or review Apple-inspired websites and web app interfaces in HTML, CSS, or a web framework. Use for browser-rendered pages, including React sites viewed on iPhone, when the user asks for Apple-style visual hierarchy, responsive product storytelling, or restrained translucent navigation in a browser.
---

# Apple-inspired web design

Identify the page's job and inspect the existing design tokens, components, routes, content, and browser support. For a product page, identify the product capability a visitor should understand and the next action they can take. For a tool, trace one real task from entry to completion. Keep the user's brand and actual content visible in these decisions.

## Choose a composition

| Page job | Composition | What to test |
| --- | --- | --- |
| Explain a product | Pair a concise claim with imagery or a live example that demonstrates it. Use distinct sections for distinct buying questions. Place the action next to the information needed to take it. | On a narrow screen, does the first example still illustrate the claim? Can a visitor reach the next step with motion disabled? |
| Help someone browse | Group peer destinations on a common grid, with a descriptive link for each. Use type, alignment, and imagery to distinguish groups. | Do title, image, and link stay together when columns collapse? Does DOM order still match reading order? |
| Help someone perform a task | Lead with the working surface and its primary control. Keep filters, selection, and the active item in context. Preserve density where it helps comparison. | Can a person complete the same task with keyboard, touch, and browser Back where navigation is involved? |

For responsive composition, typography, and measured examples, read [Reading the Apple Design page](references/composition.md). For a sticky bar, settings form, dialog, or accessibility review, read [Browser controls and verification](references/browser-behavior.md).

For a floating tools panel, check the open state at a narrow viewport **with enlarged text**. Let long labels wrap inside the available inline size and reserve room for their controls. Verify the rightmost control stays inside the viewport and Escape returns focus to the opener.

For an executable example of a product overview and its working surface, open the [photo study](examples/viewer/index.html) and compare its [viewer](examples/viewer/viewer.html).

Use HTML semantics for the interaction. A destination has an href, a command has a button, and a Boolean setting has a labeled input. Translate Apple visual ideas through the project's CSS and browser behavior. The HIG describes native platforms. When explaining a choice, identify whether it comes from a HIG principle, an observed Apple webpage, a web standard, or this project's design judgment.

Implement the requested scope in the current stack. Check the main path at wide and narrow widths and with a keyboard. For an audit, report the finding, the affected action, a code location or reproducible viewport, and a concrete fix. Identify checks you actually ran.
