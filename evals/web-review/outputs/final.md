Chrome에서 키보드 입력으로 두 문제를 재현했다.

1. **닫힌 도구에 포커스가 들어간다**(9, 15줄). 처음에 `Photo tools`에서 Tab을 두 번 누르면 보이지 않는 `Zoom`과 `Grid`를 차례로 거친다. 이때 Space를 누르면 숨겨진 Grid 설정까지 바뀐다. `.closed` 대신 패널에 `hidden`을 주고, 열고 닫을 때 `panel.hidden`과 `aria-expanded`를 함께 갱신한다. 수정 후 닫힌 상태에서 Tab은 `Photo tools`에서 `Image credit`으로 바로 가고, Shift+Tab은 바로 돌아와야 한다.
2. **도구 안에서 Escape로 닫을 수 없다**(25–28줄). `Photo tools`에서 Space로 열고 Tab으로 `Zoom`에 간 뒤 Escape를 누르면 패널이 열린 채 포커스도 그대로다. `.tools` 안에서 Escape를 처리해 열린 패널을 닫고 `opener.focus()`를 호출한다. 수정 후 `Zoom`과 `Grid` 각각에서 Escape를 눌러 `aria-expanded="false"`, 여는 버튼의 포커스 표시, 다음 Tab의 `Image credit` 이동을 확인한다.
