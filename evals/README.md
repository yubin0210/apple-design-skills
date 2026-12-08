# Running the examples and evaluations

## Generated apps and code reviews

We asked fresh agents to build a stargazing chart with expandable tools. We ran the prompt twice per platform with no skill, with v0.1.0, and with v0.2.0. We also tested v0.2.0-dev.1 once per platform while refining where the skill explains tool placement. [Recordings, results, environment, and reproduction steps](field-study/README.md)

In a separate keyboard review, all three agents found that a collapsed toolbar left hidden controls in the tab order. We reproduced the issue in Chrome by pressing Tab three times from the initial page and then Space. The Grid setting changed while its panel was closed. The original prompts and reviews are in Korean. English translations are available alongside links to the originals. [Toolbar fixture](web-review/toolbar.html) · [Translated prompts and reviews](translations.md) · [No skill](web-review/outputs/baseline.md) · [v0.1.0](web-review/outputs/published.md) · [v0.2.0](web-review/outputs/final.md)

## Run the photo viewer

From the repository root on macOS, open the web overview or the Xcode project. On the web, select **Open photo viewer**. Use the top button to edit the caption and **Tools** over the photo to zoom or mark it as a favorite. The image and scripts are bundled for local use.

```sh
open skills/apple-web-design/examples/viewer/index.html
open skills/apple-native-design/examples/viewer/PhotoStudy.xcodeproj
```

In Xcode, select the **PhotoStudy** scheme and an iPhone simulator, then choose Run or Test. Building requires the iOS 26 SDK or later. The app targets iOS 16 and later, with glass controls starting in iOS 26 and opaque controls on earlier supported versions. Both examples keep edits for the lifetime of the view. The photograph is credited to NASA and the Apollo 17 crew. [Original photograph](https://images.nasa.gov/details/as17-148-22727)

The browser checks use Python 3, Playwright, and a locally installed Google Chrome. Run these commands from the repository root.

```sh
python3 -m venv /tmp/photo-study-tests
/tmp/photo-study-tests/bin/python -m pip install playwright
/tmp/photo-study-tests/bin/python evals/verify_web.py
/tmp/photo-study-tests/bin/python evals/viewer/compare.py
```

We ran Xcode 27.2 against iPhone 16 Pro (iOS 18.6) and iPhone 17 Pro (iOS 26.0) simulators. We checked the web example in Chrome 158 at 320, 390, and 1280 CSS px. XCTest inspected accessible button names. Spoken VoiceOver output requires a separate listening test.

## Photo editor comparison

On December 8, 2026, we ran a native code review and a web implementation task with two independent Codex agents per task. Each pair inherited the same model settings, prompt, and starting file. One agent also received the relevant skill description and references. The web agents had access to neither the finished demo nor the evaluation script.

### Web implementation

The starting HTML commits the title on each keystroke and has a header wider than the viewport. The prompt asks for mobile editing and a floating toolbar while preserving the Korean labels and DOM IDs used by the tests. Open each output locally to try it. The bundled photo viewer is a separate reference implementation. [Starting HTML](viewer/start.html) · [Original prompt](viewer/prompt.txt) · [English translation](translations.md#web-implementation-prompt) · [Output without the skill](viewer/outputs/without.html) · [Output with the skill](viewer/outputs/with.html)

| Without the skill at 390 px | With the skill at 390 px |
| --- | --- |
| ![Photo journal generated without the skill](../docs/previews/without.jpg) | ![Photo journal generated with the skill](../docs/previews/with.jpg) |

| Chrome check | Without the skill | With the skill |
| --- | --- | --- |
| Edit at 320 px without horizontal overflow | Pass | Pass |
| Cancel preserves the original title | Pass | Pass |
| Escape preserves the original title | Pass | Pass |
| Escape returns focus to the edit button | Pass | Pass |
| Save and reopen to see the new title | Pass | Pass |
| Reduced transparency gives the toolbar an opaque background and disables blur | Fail | Pass |

For the last check, the script verifies that Chrome supports the media feature, then reads the toolbar's computed background alpha and filter value. These results describe one pair of implementations.

To repeat the generation, copy the starting HTML and prompt into two empty folders. Start a fresh conversation with the same model settings for each folder. Supply `apple-web-design` to one agent and ask both to retain the DOM IDs. To check your own files, run:

```sh
/tmp/photo-study-tests/bin/python evals/viewer/compare.py /path/to/without.html /path/to/with.html
```

### Native review

Both reviews found that Cancel leaves the original caption modified. Both proposed an independent draft, committing only on Save, and checking swipe-to-dismiss. The agent with the skill also cited source locations and identified its review as a code inspection. The evaluation scored the review responses. The fixture itself received no UI test in this comparison. [SwiftUI file](native-review/CaptionEditor.swift) · [Original prompt](native-review/prompt.txt) · [English reviews](translations.md#native-caption-editor) · [Original without the skill](native-review/outputs/without.md) · [Original with the skill](native-review/outputs/with.md)

## Skill selection from descriptions

Run the first command to print the two skill descriptions and the Korean and English requests. Give that output to an independent agent, save its answer for each ID as JSON, and pass the file to the same script. The second command checks the recorded answers.

```sh
python3 evals/check_routing.py
python3 evals/check_routing.py evals/routing-observed.json
```

The agent classified all six requests correctly: two native, two web, and two outside the scope of either skill. Cases include a React website viewed on an iPhone and a server-side Sign in with Apple error. This measures classification from descriptions. Automatic invocation by a particular host needs its own test. [Cases and expected answers](routing.json) · [Recorded answers](routing-observed.json)
