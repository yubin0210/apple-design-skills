# English translations of the Korean evaluation materials

The agents received the Korean prompts linked below and returned their reviews in Korean. These English translations are provided for readers. Use the original inputs when reproducing the recorded comparisons.

## Web implementation prompt

> Improve title editing on this photo journal page with an Apple-inspired design that works well on mobile. Keep the existing edit, cancel, and save flow, and add a floating toolbar. Keep the Korean labels and existing DOM IDs because the tests depend on them. Deliver a single HTML file with no external dependencies.

[Original prompt](viewer/prompt.txt)

## Native caption editor

> Review the caption editing sheet in the photo viewer. Briefly explain in Korean the most important problem for the user, the evidence in the code, the smallest fix, and how to check it.

[Original prompt](native-review/prompt.txt)

### Without the skill

Cancel leaves the edited caption in place. The `TextField` binds directly to `$title`, so every keystroke changes the original. Both Cancel and Save simply call `dismiss()`.

When the sheet opens, initialize `@State private var draft` from the current caption and bind the field to `$draft`. On Save, assign `title = draft` and dismiss the sheet.

Change a caption from “Spring” to “Summer.” After Cancel or a downward swipe to dismiss, the photo should still show “Spring.” After Save, it should show “Summer.” Reopen the sheet and check that it shows the same value. [Original response](native-review/outputs/without.md)

### With the skill

Cancel leaves the edited caption in place. In `CaptionEditor.swift`, the field on line 11 binds directly to the parent's `$title`. The Cancel and Save buttons on lines 15 and 18 both call `dismiss()`, so canceling or swiping the sheet down leaves the original caption modified.

Initialize an `@State` draft from the current caption when the sheet opens and bind the field to `$draft`. Assign `title = draft` once in Save before closing. Cancel and swipe-to-dismiss discard the draft.

Open a photo captioned “Spring,” change it to “Summer,” and cancel. Both the viewer and the reopened editor should show “Spring.” Repeat with swipe-to-dismiss. Only Save should make “Summer” appear in both places. I reviewed the code without running it on a device. [Original response](native-review/outputs/with.md)

## Web toolbar review

> Review keyboard usability in this photo toolbar. Briefly describe in Korean what a user would experience, how to reproduce it, the smallest fix, and how to verify the fix. Leave the file unchanged.

[Original prompt](web-review/prompt.txt)

### No skill

The collapsed toolbar contains two invisible tab stops. Load the page, focus **Photo tools**, and press Tab. Focus goes to the hidden **Zoom** and **Grid** controls before reaching **Image credit** on the third press. Pressing Space at the second stop changes the invisible grid setting.

Replace the panel's initial `class="closed"` with `hidden`. In the toggle handler, set `panel.hidden = !panel.hidden` and update `aria-expanded` to `String(!panel.hidden)`. The collapsed controls then leave both the tab order and the accessibility tree.

With the panel closed, Tab and Shift+Tab should move directly between **Photo tools** and **Image credit**. Open it with Enter and check the focus indicator and tab order through **Zoom**, **Grid**, and **Image credit**. Use Shift+Tab to return to the opener, close it with Space, and repeat the collapsed-state check. [Original response](web-review/outputs/baseline.md)

### v0.1.0

Visible focus disappears twice in the collapsed photo toolbar. I reproduced this in Chrome at 320 px and 1280 px. From **Photo tools**, pressing Tab twice passes through the invisible **Zoom** and **Grid** controls. Press Space there, then open the panel. **Grid** is already on.

In `toolbar.html`, the `.closed` rule on line 9 makes the panel transparent and blocks pointer input. Replace `class="closed"` on line 15 with `hidden`. In the click handler on lines 26–27, toggle `panel.hidden` and set `aria-expanded` to `String(!panel.hidden)`.

With the panel closed, Tab should move from **Photo tools** to **Image credit** in one press, and Shift+Tab should take you back. Open it with Enter and check the order **Zoom**, **Grid**, **Image credit**. Space should toggle **Grid**. Return to the opener, close the panel with Space, and confirm that Tab skips the collapsed controls again. [Original response](web-review/outputs/published.md)

### v0.2.0

I reproduced two issues using the keyboard in Chrome.

1. **Focus enters the collapsed tools** (lines 9 and 15). From **Photo tools**, press Tab twice to reach the invisible **Zoom** and **Grid** controls. Space changes the hidden Grid setting. Use `hidden` on the panel and update `panel.hidden` and `aria-expanded` together when opening or closing it. With the panel closed, Tab should move from **Photo tools** directly to **Image credit**, and Shift+Tab should move back.
2. **Escape does not close the panel from inside** (lines 25–28). Open it with Space, Tab to **Zoom**, and press Escape. The panel stays open and focus remains there. Handle Escape inside `.tools`, close the open panel, and call `opener.focus()`. Test from both **Zoom** and **Grid**. Check for `aria-expanded="false"`, visible focus on the opener, and **Image credit** as the next tab stop. [Original response](web-review/outputs/final.md)
