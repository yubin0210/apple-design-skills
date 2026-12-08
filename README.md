# Apple Design Skills

Two independent skills for coding agents that design, implement, and review user interfaces. Use the native skill for Apple apps and the web skill for browser interfaces, including websites viewed on an iPhone. Both cover what a screen looks like and what happens when someone uses it.

| Project | Skill | Example task |
| --- | --- | --- |
| SwiftUI, UIKit, or AppKit app | [apple-native-design](skills/apple-native-design/SKILL.md) | Keep the selected note when an iPad window narrows, or decide where a Liquid Glass control belongs. |
| HTML/CSS, React, or another web framework | [apple-web-design](skills/apple-web-design/SKILL.md) | Build a responsive product page, or check text contrast and keyboard focus under a translucent header. |

## Install

Choose your coding agent below and run the command for the skill you want from your project root. These commands use Node.js and npm (`npx`) and install into the current project. Add `--global` to a command to make that skill available across projects for your user account.

### Codex

```sh
# Native Apple apps
npx skills add yubin0210/apple-design-skills --agent codex --skill apple-native-design -y

# Websites and web apps
npx skills add yubin0210/apple-design-skills --agent codex --skill apple-web-design -y
```

In the Codex CLI or IDE extension, type `$` to select the installed skill, or enter `/skills` to see the list. [Codex skills](https://developers.openai.com/codex/skills/)

### Claude Code

```sh
# Native Apple apps
npx skills add yubin0210/apple-design-skills --agent claude-code --skill apple-native-design -y

# Websites and web apps
npx skills add yubin0210/apple-design-skills --agent claude-code --skill apple-web-design -y
```

In Claude Code, enter `/apple-native-design` or `/apple-web-design` followed by your request. [Claude Code skills](https://code.claude.com/docs/en/skills)

### Google Antigravity

```sh
# Native Apple apps
npx skills add yubin0210/apple-design-skills --agent antigravity --skill apple-native-design -y

# Websites and web apps
npx skills add yubin0210/apple-design-skills --agent antigravity --skill apple-web-design -y
```

In the Antigravity App or CLI, enter `/apple-native-design` or `/apple-web-design`. If the CLI was open during installation, run `/skills reload`. In the standalone IDE, check **Customizations** in the agent side panel for the installed skill. [Antigravity skills](https://antigravity.google/docs/skills/)

### Manual installation and other agents

Clone this repository and copy the entire `skills/apple-native-design` or `skills/apple-web-design` folder into one of the directories below. Create the destination directory if needed. The resulting path should end in, for example, `apple-web-design/SKILL.md`, with its `references/` and `examples/` folders alongside it.

| Agent | Project directory (relative to the project root) | User directory (all projects) |
| --- | --- | --- |
| Codex | `.agents/skills/` | `~/.agents/skills/` |
| Claude Code | `.claude/skills/` | `~/.claude/skills/` |
| Google Antigravity | `.agents/skills/` | `~/.gemini/config/skills/` |

For another agent supported by the installer, use its `--agent` identifier with either skill. [Installer's supported agents and directories](https://github.com/vercel-labs/skills/blob/main/docs/agents.md)

## Try a prompt

Invoke the skill using your agent's syntax above, then describe the task in your project's language.

**Native app** (Codex example)

> $apple-native-design Review the iPad navigation in this SwiftUI notes app. When I narrow the window and widen it again, the selected note disappears. Find the cause, fix it, and tell me which behavior you verified.

**Web** (Claude Code or Antigravity App/CLI example)

> /apple-web-design Build a product page for this audio editor. Show how to select a range on a real waveform in the first screen. Keep the demo instructions and the link to try it accessible on small screens and with reduced motion enabled.

## What changed between v0.1.0 and v0.2.0?

We gave fresh agents the same stargazing app prompt twice per condition. We ran the generated interfaces in iOS simulators and Chrome. Each fraction counts implementations that passed a check on this task.

| Check | No skill | v0.1.0 | v0.2.0 |
| --- | ---: | ---: | ---: |
| The iOS tools button sits inside the chart | 1/2 | 0/2 | 2/2 |
| The web page fits a 320 CSS px viewport at 200% root font size | 2/2 | 1/2 | 2/2 |

In one v0.1.0 web implementation, opening the tools at the larger text size made the document 329 px wide. Both v0.2.0 implementations kept the controls usable within 320 px. The study includes recordings, source code, and instructions for repeating the checks. [Field study](evals/field-study/README.md) · [Generated SwiftUI screens](evals/field-study/native/outputs) · [Standalone HTML files](evals/field-study/web/outputs)

## Run the photo viewer

The **Photo study** examples use the same Apollo 17 photograph. In the iOS app, edit the caption from the system toolbar or expand the controls over the image to zoom and mark it as a favorite. On the web, open the viewer from the overview page and try the same actions with the keyboard.

| iOS viewer | Web viewer |
| --- | --- |
| <img src="docs/previews/native.jpg" alt="Zoom and favorite controls expanded over the Earth photograph in the iOS viewer" width="205"> | <img src="docs/previews/viewer.jpg" alt="Web viewer with an Earth photograph and editing controls" width="550"> |

After cloning the repository, run the Xcode project or open the web example locally. [Xcode project](skills/apple-native-design/examples/viewer/PhotoStudy.xcodeproj) · [Web overview](skills/apple-web-design/examples/viewer/index.html) · [Overview screenshot](docs/previews/overview.jpg) · [Test instructions](evals/README.md) · [Coverage by topic](docs/coverage.md)

In a separate editing task, the web implementations with and without the skill both handled Cancel and Save correctly. The implementation with the skill also switched to an opaque toolbar when the browser requested reduced transparency. In a native code review, both agents found that Cancel left the original caption modified. [Comparison, screenshots, and original outputs](evals/README.md#photo-editor-comparison)

## Sources and license

We reviewed Apple Design and its linked resources using Aside on December 8, 2026. The skill references link each design decision to its source.

- The native skill translates Apple's platform and component guidance into implementation choices. For example, it asks an agent to check the system navigation bar and existing background overrides before changing its material. [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/) · [Adopting Liquid Glass](https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass)
- The web skill draws on observations of the Apple Design site at two viewport widths. Its layout guide identifies the measured values and gives CSS examples for adapting them to other products. Its keyboard and reflow checks draw on web accessibility guidance. [Apple Design](https://developer.apple.com/design/) · [WCAG reflow guidance](https://www.w3.org/WAI/WCAG22/Understanding/reflow.html)
- The references explain when to use SF Symbols, Icon Composer, and Apple's Figma and Sketch resources. [SF Symbols](https://developer.apple.com/sf-symbols/) · [Icon Composer](https://developer.apple.com/icon-composer/) · [Apple Design Resources](https://developer.apple.com/design/resources/)

This is an independent community project. The original skill documentation and examples use the MIT license. Apple materials and trademarks are subject to their owners' terms. The Earth image is credited to NASA and the Apollo 17 crew. [MIT license](LICENSE) · [Photo credit and usage](skills/apple-web-design/examples/viewer/PHOTO.md)
