# Apple Design Skills

코딩 에이전트가 Apple 플랫폼 앱과 Apple 디자인에서 영감을 받은 웹을 구현하고 리뷰할 때 쓰는 두 가지 독립 스킬입니다. 같은 설정 화면도 네이티브 스킬은 시스템 컨트롤과 VoiceOver를, 웹 스킬은 HTML 입력 요소와 브라우저의 포커스 동작을 기준으로 판단합니다.

| 내 프로젝트 | 설치할 스킬 | 사용 예 |
| --- | --- | --- |
| SwiftUI, UIKit, AppKit 기반 앱 | [apple-native-design](skills/apple-native-design/SKILL.md) | iPad 창을 좁혀도 편집 중인 항목을 유지하기, 기존 툴바에 Liquid Glass 적용 여부 판단하기 |
| HTML/CSS, React 등으로 만든 웹사이트·웹 앱 | [apple-web-design](skills/apple-web-design/SKILL.md) | 콘텐츠 유형별 반응형 그리드 만들기, 반투명 헤더 아래의 텍스트 대비와 키보드 포커스 점검하기 |

## 설치

프로젝트 폴더에서 원하는 스킬의 명령을 실행하세요.

**Apple 네이티브 앱**

```sh
npx skills add yubin0210/apple-design-skills --skill apple-native-design
```

**웹사이트·웹 앱**

```sh
npx skills add yubin0210/apple-design-skills --skill apple-web-design
```

수동으로 설치하려면 저장소를 내려받은 뒤 루트에서 사용할 스킬의 폴더를 복사하세요. 다음은 Codex 사용자 계정에 네이티브 스킬을 처음 설치하는 예입니다. 웹 스킬은 첫 줄을 `skill=apple-web-design`으로 바꿔 같은 방법으로 설치할 수 있습니다.

```sh
skill=apple-native-design
mkdir -p ~/.agents/skills
cp -R "skills/$skill" ~/.agents/skills/
```

특정 프로젝트에만 적용하려면 해당 프로젝트의 `.agents/skills/`에 스킬 폴더 전체를 복사하세요. 다른 코딩 에이전트에서는 해당 도구가 읽는 스킬 디렉터리에 폴더 전체를 넣으세요. 각 스킬은 독립적으로 동작하며 별도의 패키지나 Aside 설치가 필요하지 않습니다.

## 사용 예시

**네이티브 앱**

> $apple-native-design 이 SwiftUI 메모 앱의 iPad 탐색을 리뷰해 줘. 창을 좁혔다 다시 넓히면 선택한 메모가 풀려. 원인을 찾아 수정하고 확인한 동작을 알려줘.

**웹**

> $apple-web-design 오디오 편집기의 소개 페이지를 만들어 줘. 첫 화면에서는 실제 파형으로 구간 편집을 보여주고, 작은 화면과 모션 감소 설정에서도 데모 설명과 체험 링크에 접근할 수 있게 해줘.

공개용 에이전트 지침은 영어로 작성했습니다. 요청과 결과물에는 프로젝트에서 사용하는 언어를 쓸 수 있습니다.

## 자료와 해석

2026년 12월 8일에 Aside로 Apple Design과 연결된 자료를 확인했습니다. 스킬의 각 참고 문서는 해당 판단의 근거가 되는 원문을 연결합니다.

- 네이티브 스킬은 HIG의 플랫폼·컴포넌트별 권장 사항을 구현 선택과 검증 동작으로 풀었습니다. 예를 들어 탐색 바의 재질을 바꾸기 전에 시스템 바의 기본 동작과 기존 배경 오버라이드를 확인합니다. [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/) · [Adopting Liquid Glass](https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass)
- 웹 스킬은 Apple Developer Design 페이지의 실제 레이아웃을 두 화면 너비에서 관찰했습니다. 관찰값과 CSS 예시를 구별해 다른 제품의 글꼴 크기나 여백을 그대로 고정하지 않도록 했습니다. 키보드·확대·포인터 검증에는 웹 접근성 기준을 연결했습니다. [Apple Design](https://developer.apple.com/design/) · [WCAG 리플로 지침](https://www.w3.org/WAI/WCAG22/Understanding/reflow.html)
- SF Symbols, Icon Composer, Figma·Sketch 템플릿은 용도와 선택 기준을 설명하고 공식 배포처로 연결합니다. [SF Symbols](https://developer.apple.com/sf-symbols/) · [Icon Composer](https://developer.apple.com/icon-composer/) · [Apple Design Resources](https://developer.apple.com/design/resources/)

이 저장소는 커뮤니티가 독립적으로 작성한 프로젝트입니다. 직접 작성한 스킬 문서와 예제에는 [MIT 라이선스](LICENSE)가 적용됩니다. Apple 자료와 상표에는 각 권리자의 조건이 적용됩니다.
