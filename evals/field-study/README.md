# Testing expandable tools on a star chart

We asked agents to draw a recognizable star chart and put expandable tools over it. Users should be able to turn constellation lines and star names on independently and keep those settings after closing the tools. The SwiftUI prompt asks for a system Liquid Glass transition on iOS 26 and working controls back to iOS 16. The web prompt asks for keyboard access and focus restoration after Escape. [SwiftUI prompt](native/prompt.txt) · [Web prompt](web/prompt.txt)

| First generated screen | No skill | v0.1.0 | v0.2.0 |
| --- | --- | --- | --- |
| Expanded tools on iOS 26 | <img src="results/previews/native-baseline.jpg" width="185" alt="Tools at the bottom of the screen, below the chart"> | <img src="results/previews/native-published.jpg" width="185" alt="v0.1.0 tools near the bottom edge, below the constellation"> | <img src="results/previews/native-final.jpg" width="185" alt="v0.2.0 tools inside the lower right corner of the chart"> |
| Recording of the tools opening | [No skill (MP4)](results/previews/native-baseline.mp4) | [v0.1.0 (MP4)](results/previews/native-published.mp4) | [v0.2.0 (MP4)](results/previews/native-final.mp4) |
| Chrome at 320 CSS px | <img src="results/previews/web-baseline.jpg" width="185" alt="Web chart generated without the skill"> | <img src="results/previews/web-published.jpg" width="185" alt="Web chart generated with v0.1.0"> | <img src="results/previews/web-final.jpg" width="185" alt="Web chart generated with v0.2.0"> |

## Study design

- On December 8, 2026, each generation started in a fresh Codex conversation and working directory, using the same prompt and model settings for its platform. Agents assigned a skill received its directory, including the references and photo viewer example. The completed star charts and shared evaluation scripts were withheld. The repository contains the code as generated. [SwiftUI outputs](native/outputs) · [HTML outputs](web/outputs)
- In filenames and JSON keys, `baseline` means no skill, `published` means v0.1.0, and `final` means v0.2.0. The v0.1.0 tag was assigned retrospectively to the public commit used for the comparison, `959757b`. Each condition has two independent generations. The suffix `-2` identifies the second. [v0.1.0 source](https://github.com/yubin0210/apple-design-skills/tree/v0.1.0) · [v0.2.0 source](https://github.com/yubin0210/apple-design-skills/tree/v0.2.0)
- The `revised` condition, **v0.2.0-dev.1**, is a development snapshot tested once per platform. To reconstruct it, apply the patch to v0.1.0 using `git apply --unidiff-zero`. [Development patch](intermediate.patch)
- After inspecting the first screens, we added a placement check and applied it to every output. We used this same task to refine the skill, which limits what the results can tell us about other tasks. Running the same Swift source on two iOS versions checks compatibility. Each source counts as one generation.

## Results

| Implementations passing each check | No skill | v0.1.0 | v0.2.0-dev.1 | v0.2.0 |
| --- | ---: | ---: | ---: | ---: |
| iOS tools button center is inside the chart frame when expanded | 1/2 | 0/2 | 0/1 | 2/2 |
| Web document fits a 320 CSS px viewport at 200% root font size | 2/2 | 1/2 | 1/1 | 2/2 |
| Tab reaches both web controls and Escape returns focus to the opener | 2/2 | 2/2 | 1/1 | 2/2 |

**iOS placement.** In the first v0.1.0 app, the chart ended about 535 pt from the top of the screen. The tools button worked, but its center sat at 806 pt. Additional guidance in v0.2.0-dev.1 still produced an off-chart button. In v0.2.0, the skill's entry document tells the agent to attach the overlay to the drawing view after sizing it. In the first v0.2.0 app, the chart extended to about 677 pt and the button center sat at 640 pt. The second no-skill app also passed. The first outputs under all three main conditions used the system glass container and glass effect identifiers. The recordings show the transitions for visual inspection. Animation smoothness was not scored. [Coordinates, state checks, and pixel changes](results/native.json)

**Web layout.** Doubling the root font size made the first v0.1.0 document 329 px wide. The v0.2.0 instructions ask agents to test an open panel at narrow widths with enlarged text and let long labels wrap. In the two v0.2.0 implementations the opener text grew from 14 to 28 px and from 16 to 32 px. Both pages fit. The first no-skill opener stayed fixed at 14 px, so its passing width check involved a different text layout. We also measured pixel changes within the chart in Chrome after enabling each layer and collapsing the tools. [Web results](results/web.json)

**Accessibility.** The narrow iOS test constrains the host to 320 pt and sets Dynamic Type to `accessibility5`. It checks that all three controls have accessible names, respond to taps, have targets at least 44 pt on each axis, fit the available width, and avoid overlap. On a separate iOS 26 simulator we enabled both Reduce Motion and Reduce Transparency, verified the two SwiftUI environment values, and operated both layer controls. The first app from each of the four conditions passed. Spoken VoiceOver output, physical-device performance, and Safari rendering remain unmeasured. [Preference results](results/preferences.json) · [v0.2.0 with both preferences enabled](results/previews/reduced-final.jpg)

## Run the checks

The recorded runs used Xcode 27.2 (27B52), iPhone 16 Pro (iOS 18.6) and iPhone 17 Pro (iOS 26.0) simulators, and Chrome 158.0.8127.108. The SwiftUI app targets iOS 16 and later. Run the following from the repository root with a local Chrome installation available.

```sh
python3 -m venv /tmp/apple-chart-eval
source /tmp/apple-chart-eval/bin/activate
python -m pip install Pillow playwright
python evals/field-study/web/check.py evals/field-study/web/outputs/*.html
xcrun simctl list devices available
# Set DEVICE to the simulator UDID you want to use.
python evals/field-study/native/run.py evals/field-study/native/outputs/final.swift "$DEVICE" /tmp/chart-final.xcresult
python evals/field-study/native/report.py /tmp/chart-final.xcresult
```

Choose a new result bundle path for each run. To record the disclosure interaction, boot the simulator and add `--record /tmp/chart.mov` to the native run command. For the preferences check, enable Reduce Motion and Reduce Transparency in Settings on a separate simulator and run with `--preferences` and a fresh result path. The web checker accepts `--captures DIRECTORY` to save PNGs of the expanded tools.

The native placement test finds the chart's description and frame in the accessibility tree and checks whether the button's center falls inside. If it cannot identify a chart in a new output, it records a skip. The web transparency check emulates the preference and inspects backdrop blur on the controls and their ancestors. Pixel differences help confirm that the content changed. Legibility and chart accuracy still need visual review.
