# 별자리 차트에서 확장형 도구를 검증한 방법

에이전트에 별자리 차트와 그 위에서 펼쳐지는 도구를 처음부터 만들어 달라고 요청했습니다. 도구를 닫았다 열어도 별자리 연결선과 별 이름을 독립적으로 켜고 끌 수 있어야 합니다. iOS에는 시스템 Liquid Glass 전환과 구버전 대체 동작을, 웹에는 키보드 조작과 Escape 포커스 복귀를 요청했습니다. [SwiftUI 요청](native/prompt.txt) · [웹 요청](web/prompt.txt)

| 첫 생성 결과 | 스킬 미적용 | v0.1.0 | v0.2.0 |
| --- | --- | --- | --- |
| iOS 26에서 펼친 도구 | <img src="results/previews/native-baseline.jpg" width="185" alt="차트 아래 화면 끝에 도구가 놓인 미적용본"> | <img src="results/previews/native-published.jpg" width="185" alt="별자리 아래 화면 끝에 도구가 놓인 v0.1.0"> | <img src="results/previews/native-final.jpg" width="185" alt="차트 오른쪽 아래에 도구가 놓인 v0.2.0"> |
| 실제 펼치기 녹화 | [MP4](results/previews/native-baseline.mp4) | [MP4](results/previews/native-published.mp4) | [MP4](results/previews/native-final.mp4) |
| Chrome 320px | <img src="results/previews/web-baseline.jpg" width="185" alt="미적용 웹 별자리 화면"> | <img src="results/previews/web-published.jpg" width="185" alt="v0.1.0 웹 별자리 화면"> | <img src="results/previews/web-final.jpg" width="185" alt="v0.2.0 웹 별자리 화면"> |

## 실험 조건

- 2026-12-08, 각 플랫폼과 조건마다 새 Codex 대화에 같은 모델 설정과 요청을 제공했습니다. 생성 작업은 각자의 작업 폴더에서 수행했습니다. 스킬 적용 조건에는 참고 문서와 사진 뷰어 예제가 포함된 스킬 폴더를 제공했습니다. 별자리 완성본과 공통 채점기는 제공하지 않았습니다. 결과 코드는 생성된 그대로 보관했습니다. [SwiftUI 원본](native/outputs) · [HTML 원본](web/outputs)
- 결과 파일명과 JSON 키에서 `baseline`은 스킬 미적용, `published`는 [v0.1.0](https://github.com/yubin0210/apple-design-skills/tree/v0.1.0), `final`은 [v0.2.0](https://github.com/yubin0210/apple-design-skills/tree/v0.2.0)을 뜻합니다. v0.1.0은 비교에 사용한 공개 커밋 `959757b`에 소급해 붙인 태그입니다. 세 조건은 각각 두 번 생성했고, 두 번째 결과의 파일명에는 `-2`가 붙습니다.
- `revised`는 플랫폼마다 한 번 시험한 개발 스냅샷입니다. 이 문서에서는 **v0.2.0-dev.1**로 표기합니다. v0.1.0에 [실험용 패치](intermediate.patch)를 `git apply --unidiff-zero`로 적용하면 재현할 수 있습니다.
- 첫 화면들을 본 뒤 차트 배치 검사를 추가해 모든 결과에 동일하게 적용했습니다. 진단에 쓴 과제로 지침을 고쳤으므로 이 수치는 새로운 과제에서 기대할 성공률을 추정하는 데 사용할 수 없습니다. iOS 두 버전은 같은 소스의 호환성 확인입니다.

## 무엇이 달라졌나

| 같은 조건에서 통과한 생성물 수 | 미적용 | v0.1.0 | v0.2.0-dev.1 | v0.2.0 |
| --- | ---: | ---: | ---: | ---: |
| iOS 펼치기 버튼 중심이 실제 차트 프레임 안에 있음 | 1/2 | 0/2 | 0/1 | 2/2 |
| 웹 320px에 기본 글자 크기 200%를 함께 적용해도 문서 가로 넘침이 없음 | 2/2 | 1/2 | 1/1 | 2/2 |
| 웹에서 두 옵션 모두 Tab으로 도달 가능, Escape로 닫힌 뒤 여는 버튼에 포커스 복귀 | 2/2 | 2/2 | 1/1 | 2/2 |

**iOS.** v0.1.0으로 만든 앱은 버튼이 잘 작동해도 차트 바깥의 화면 하단에 도구를 놓았습니다. 첫 생성에서 v0.1.0의 차트 하단은 약 535pt, 열린 도구 버튼의 중심은 806pt였습니다. v0.2.0-dev.1에 설명을 보강해도 같은 문제가 남았습니다. v0.2.0은 에이전트가 처음 읽는 문서에 크기가 정해진 실제 그림 뷰에 오버레이를 붙이는 순서를 담았습니다. 첫 생성 결과는 차트가 약 677pt까지 이어졌고 버튼 중심은 640pt였습니다. 미적용 두 번째 앱도 위치 검사를 통과했습니다. 세 주요 조건 모두 첫 생성부터 시스템 유리 컨테이너와 식별자를 사용했습니다. 녹화는 실제 전환의 육안 비교용이며 애니메이션의 부드러움에 점수를 매기지는 않았습니다. [좌표·상태 검사·화면 변화량](results/native.json)

**웹.** v0.1.0 첫 생성물은 기본 글자를 두 배로 키우자 문서가 329px로 늘어났습니다. v0.2.0은 작은 화면과 큰 글자를 함께 적용해 펼친 패널을 검사하고 긴 라벨이 줄바꿈되도록 안내합니다. v0.2.0에서 생성한 두 화면의 여는 버튼 글자는 각각 14→28px, 16→32px로 커졌고 두 화면 모두 가로 넘침이 없었습니다. 미적용 첫 생성물의 여는 버튼은 14px로 고정되어 있어 같은 너비 검사 통과의 의미가 다릅니다. Chrome에서 연결선과 별 이름을 각각 켜고 도구를 닫아 차트 영역의 픽셀 변화도 측정했습니다. [웹 결과 전체](results/web.json)

**접근성.** iOS의 좁은 화면 검사는 호스트 너비를 320pt로 제한하고 Dynamic Type을 accessibility5로 설정한 뒤 세 버튼의 접근 가능한 이름·터치 가능 여부·44pt 최소 크기·겹침을 검사합니다. iOS 26의 별도 시뮬레이터에서는 실제 모션 감소와 투명도 감소를 동시에 켰습니다. 각 조건의 첫 앱에서 SwiftUI 환경값 두 개가 모두 활성인지 확인한 뒤 연결선과 이름을 조작했습니다. 네 앱 모두 통과했습니다. 실제 VoiceOver 음성, 실기기 성능, Safari 렌더링은 이번 비교의 측정 범위 밖입니다. [설정 검사 결과](results/preferences.json) · [설정 활성 상태의 v0.2.0 화면](results/previews/reduced-final.jpg)

## 보관된 결과를 다시 실행하기

Xcode 27.2(27B52), iPhone 16 Pro 시뮬레이터(iOS 18.6), iPhone 17 Pro 시뮬레이터(iOS 26.0), Chrome 158.0.8127.108에서 실행했습니다. SwiftUI 앱의 최소 배포 대상은 iOS 16입니다. 아래 명령은 저장소 루트에서 실행합니다. Python에 Pillow와 Playwright가 필요합니다.

```sh
python3 -m venv /tmp/apple-chart-eval
source /tmp/apple-chart-eval/bin/activate
python -m pip install Pillow playwright
python evals/field-study/web/check.py evals/field-study/web/outputs/*.html
xcrun simctl list devices available
# DEVICE에 사용할 시뮬레이터 UDID를 지정하세요.
python evals/field-study/native/run.py evals/field-study/native/outputs/final.swift "$DEVICE" /tmp/chart-final.xcresult
python evals/field-study/native/report.py /tmp/chart-final.xcresult
```

결과 번들은 실행마다 새 경로를 사용하세요. 녹화하려면 시뮬레이터를 부팅하고 표준 실행 명령에 `--record /tmp/chart.mov`를 추가하세요. 설정 검사는 별도 시뮬레이터의 설정 앱에서 동작 줄이기와 투명도 줄이기를 켠 뒤 새 결과 경로로 `--preferences`를 추가해 실행합니다. 웹 검사기의 `--captures`에는 펼친 상태의 PNG를 저장할 디렉터리를 지정할 수 있습니다.

네이티브 위치 검사는 접근성 트리에서 차트 자체의 설명과 프레임을 찾아 여는 버튼의 중심점을 대조합니다. 차트를 식별할 수 없는 새로운 출력은 건너뜀으로 기록합니다. 웹의 투명도 감소 검사는 해당 기능을 에뮬레이션한 뒤 컨트롤과 조상 요소의 배경 블러를 확인합니다. 픽셀 변화량은 내용 변경을 살펴보는 근거이며 글자의 가독성이나 그림의 정확도까지 판정하지 않습니다.
