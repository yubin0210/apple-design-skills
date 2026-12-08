# 어디까지 다루나요?

2026-12-08 기준입니다. 표의 ‘원칙’은 에이전트가 설계 선택에 활용할 수 있는 지침, ‘실행’은 저장소에서 열 수 있는 구현을 뜻합니다.

| 주제 | 플랫폼과 자료 | 제공 깊이 | 확인한 범위 |
| --- | --- | --- | --- |
| 시스템 툴바와 확장형 Liquid Glass 도구 | [SwiftUI 재질 가이드](../skills/apple-native-design/references/appearance.md), [사진 뷰어](../skills/apple-native-design/examples/viewer/PhotoViewer.swift) | 선택 기준, 코드, 실행 | 사진 뷰어 조작과 독립 생성 앱의 차트 위 버튼 위치, iOS 26 펼치기 녹화. [생성 앱 비교](../evals/field-study/README.md) |
| 편집 시트와 초안 | [SwiftUI 시트와 검사](../skills/apple-native-design/references/interaction-checks.md) | 원칙, 리뷰 예시, 실행 | 사진 캡션 편집 후 취소·저장 및 다시 열기 |
| iPad 창 크기 변경, macOS·watchOS·tvOS·visionOS 입력 | [플랫폼별 의사결정](../skills/apple-native-design/references/platforms.md) | 원칙과 수동 확인 절차 | 기기별 실제 입력과 창 크기 변경은 수동 확인 대상 |
| UIKit·AppKit, SF Symbols, 앱 아이콘 | [네이티브 스킬](../skills/apple-native-design/SKILL.md), [공식 자료 선택](../skills/apple-native-design/references/appearance.md) | 플랫폼 지침과 공식 API·제작 도구 안내 | 실행 예제의 프레임워크는 SwiftUI |
| Dynamic Type, VoiceOver, 명암 | [접근성 확인 절차](../skills/apple-native-design/references/interaction-checks.md) | 시스템 컨트롤 사용 예와 수동 확인 절차 | 생성 앱에서 320pt·최대 Dynamic Type의 버튼 크기와 겹침, 모션·투명도 감소 동시 설정에서 조작을 검사. 실제 VoiceOver 음성은 수동 확인 대상 |
| 소개 페이지와 조작 화면의 시각적 위계 | [웹 구성 가이드](../skills/apple-web-design/references/composition.md), [웹 예제](../skills/apple-web-design/examples/viewer/index.html) | 실측 사례, CSS, 실행 | Chrome에서 320·390·1280 CSS px, 화면 전환과 브라우저 뒤로 가기 |
| 반투명 도구 막대와 편집 대화상자 | [브라우저 동작](../skills/apple-web-design/references/browser-behavior.md) | CSS, 리뷰 예시, 실행 | Chrome에서 불투명 대체 배경, 모션 감소, 키보드 조작, Escape 포커스 복귀, 별자리 차트 도구의 320px·200% 글자 설정 조합 |
| 그 밖의 HIG 패턴과 기술별 통합 | [Apple HIG](https://developer.apple.com/design/human-interface-guidelines/) | 공식 지침 탐색 | 새 주제는 대상 플랫폼과 SDK의 원문에서 확인 |

Apple이 재질, 내비게이션 또는 접근성 지침을 갱신하면 관련 행의 공식 문서와 예제를 대조하고 [검증 절차](../evals/README.md)를 다시 실행하세요. 웹에서 관찰한 수치와 브라우저 구현은 웹 참고 문서에 별도로 기록합니다.
