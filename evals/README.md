# 예제와 스킬의 검증 방법

## 처음부터 만든 앱과 코드 리뷰

별자리 차트와 확장형 도구를 스킬 미적용·v0.1.0·v0.2.0 조건에서 각각 두 번 생성했습니다. 실험용 v0.2.0-dev.1도 플랫폼마다 한 번씩 실행해 지침을 어디에 담았을 때 차이가 나는지 살폈습니다. [비교 영상, 결과표, 환경과 재현 절차](field-study/README.md)

닫힌 도구 막대의 키보드 사용성을 검토하는 별도 과제에서는 세 응답 모두 숨은 컨트롤이 Tab 순서에 남는 문제를 발견했습니다. Chrome에서 초기 상태로 Tab 세 번 후 Space를 누르면 접힌 패널의 Grid가 켜지는 것을 확인했습니다. [HTML](web-review/toolbar.html) · [요청](web-review/prompt.txt) · [미적용](web-review/outputs/baseline.md) · [v0.1.0](web-review/outputs/published.md) · [v0.2.0](web-review/outputs/final.md)

## 사진 뷰어 실행

저장소 루트에서 웹 소개 화면을 열고 **Open photo viewer**를 선택하세요. 캡션 편집은 상단 버튼, 확대와 즐겨찾기는 사진 위의 **Tools**에서 사용할 수 있습니다. 사진과 스크립트를 함께 제공하므로 로컬 파일로 실행할 수 있습니다.

```sh
open skills/apple-web-design/examples/viewer/index.html
open skills/apple-native-design/examples/viewer/PhotoStudy.xcodeproj
```

Xcode에서는 **PhotoStudy** 스킴과 iPhone 시뮬레이터를 선택해 Run 또는 Test를 실행하세요. iOS 26 이상의 SDK가 필요하고 앱의 최소 배포 대상은 iOS 16입니다. iOS 26 이상에서 유리 컨트롤을, iOS 26 미만의 지원 기기에서 불투명 컨트롤을 확인할 수 있습니다. 앱과 웹 모두 현재 뷰에서만 편집값을 보관합니다. 사진은 NASA / Apollo 17 crew에 귀속됩니다. [사진 원본](https://images.nasa.gov/details/as17-148-22727)

웹 자동 확인은 Python 3, Playwright와 로컬 Google Chrome을 사용합니다. 테스트 의존성은 스킬 설치와 별도입니다. 다음 명령은 저장소 루트에서 실행합니다.

```sh
python3 -m venv /tmp/photo-study-tests
/tmp/photo-study-tests/bin/python -m pip install playwright
/tmp/photo-study-tests/bin/python evals/verify_web.py
/tmp/photo-study-tests/bin/python evals/viewer/compare.py
```

이번 검증에는 Xcode 27.2에서 iPhone 16 Pro(iOS 18.6)와 iPhone 17 Pro(iOS 26.0) 시뮬레이터를 사용했습니다. 웹 예제는 Chrome 158에서 320·390·1280 CSS px로 확인했습니다. XCTest의 버튼 이름 검사는 실제 VoiceOver 음성 검증과 별개입니다.

## 같은 요청의 적용 전후 비교

2026-12-08에 네이티브 리뷰와 웹 구현을 각각 두 번 실행했습니다. 각 쌍은 같은 모델 설정을 상속하는 별도 Codex 에이전트로 실행했고, 같은 입력과 요청을 제공했습니다. 한쪽에만 해당 스킬 설명과 참고 문서를 제공했습니다. 웹 구현 에이전트에는 완성된 데모와 평가 스크립트를 제공하지 않았습니다. 새 실행에서는 결과가 달라질 수 있습니다.

### 웹 구현

[시작 HTML](viewer/start.html)에는 제목을 입력 즉시 원본에 반영하는 동작과 화면보다 넓은 헤더가 있습니다. [한국어 요청](viewer/prompt.txt)은 모바일 편집과 떠 있는 도구 막대를 요구합니다. 각 에이전트가 작성한 [미적용 HTML](viewer/outputs/without.html)과 [적용 HTML](viewer/outputs/with.html)을 브라우저에서 직접 열 수 있습니다. 사진 뷰어의 대표 데모는 별도로 사람이 재현할 수 있게 작성한 참고 구현입니다.

| 390px 미적용 화면 | 390px 적용 화면 |
| --- | --- |
| ![미적용 사진 기록 페이지](../docs/previews/without.jpg) | ![적용 사진 기록 페이지](../docs/previews/with.jpg) |

| Chrome에서 검사한 동작 | 미적용 | 적용 |
| --- | --- | --- |
| 320px 화면에서 가로 넘침 없이 편집 가능 | 통과 | 통과 |
| Cancel 후 원래 제목 보존 | 통과 | 통과 |
| Escape 후 원래 제목 보존 | 통과 | 통과 |
| Escape 후 편집 버튼으로 포커스 복귀 | 통과 | 통과 |
| 저장 후 다시 열면 새 제목 표시 | 통과 | 통과 |
| 투명도 감소 요청 시 도구 막대가 불투명하고 블러가 꺼짐 | 실패 | 통과 |

마지막 항목은 Chrome이 해당 미디어 기능을 지원하는지 확인하고 실제로 그려질 막대의 배경 알파와 계산된 필터 값을 읽습니다. 각 결과에 같은 검사를 적용합니다. 미적용 버전도 취소와 저장을 올바르게 처리했습니다. 한 쌍의 사례로 전반적인 성능 향상이나 시각적 우열을 추정할 수는 없습니다.

다시 생성하려면 두 빈 폴더에 각각 시작 HTML과 요청을 복사하고 동일한 모델·설정에서 새 대화로 실행하세요. 한쪽에만 `apple-web-design`을 제공하고 양쪽 모두 기존 DOM ID를 유지하게 합니다. 결과 파일을 직접 지정해 검사할 수 있습니다.

```sh
/tmp/photo-study-tests/bin/python evals/viewer/compare.py /path/to/without.html /path/to/with.html
```

### 네이티브 리뷰

같은 [SwiftUI 파일](native-review/CaptionEditor.swift)과 [요청](native-review/prompt.txt)에 대해 두 답변 모두 취소 시 원본을 바꾸는 결함, 분리된 초안과 저장 시 반영, 쓸어 닫기 재확인을 제시했습니다. 적용 답변은 코드 위치와 소스 검토만 수행했다는 사실을 적었습니다. 이 과제에서 핵심 결함 발견 여부는 동률입니다. 원문을 비교하려면 [미적용 리뷰](native-review/outputs/without.md)와 [적용 리뷰](native-review/outputs/with.md)를 확인하세요. 평가 대상은 리뷰 답변이며 이 파일 자체의 UI 테스트는 수행하지 않았습니다.

## 설명만 보고 올바른 스킬을 고르는지

`python3 evals/check_routing.py`는 두 설명과 한국어·영어 요청만 출력합니다. 이 출력을 독립적인 에이전트에 주고, 각 ID의 답을 JSON으로 저장한 뒤 검사하세요.

```sh
python3 evals/check_routing.py
python3 evals/check_routing.py evals/routing-observed.json
```

독립 에이전트가 네이티브 2개, 웹 2개, 둘 다 해당 없는 2개를 모두 맞혔습니다. iPhone에서 여는 React 웹, Apple 로그인 서버 오류처럼 플랫폼 이름만으로는 결정하기 어려운 사례를 포함합니다. 설명을 읽은 모델의 분류 결과이며 특정 호스트의 자동 호출률은 별도 측정이 필요합니다. [문항과 기대값](routing.json) · [실제 응답](routing-observed.json)
