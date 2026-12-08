**닫힌 사진 도구에서 포커스가 두 번 사라집니다.** Chrome에서 화면 너비 320px와 1280px로 재현했습니다. 페이지를 열고 `Photo tools`에 포커스를 둔 뒤 Tab을 두 번 누르면 보이지 않는 `Zoom`과 `Grid`를 차례로 거칩니다. 여기서 Space를 누른 뒤 도구를 열면 이미 `Grid`가 켜져 있습니다.

**최소 수정** — `toolbar.html` 9행의 `.closed`는 패널을 투명하게 하고 포인터 입력만 차단합니다. 15행의 `class="closed"`를 `hidden`으로 바꾸고, 26–27행에서 클릭할 때마다 `panel.hidden`을 반전한 뒤 `aria-expanded`를 `String(!panel.hidden)`으로 맞추세요.

**수정 후 확인** — 닫힌 상태에서는 Tab 한 번으로 `Photo tools`에서 `Image credit`으로, Shift+Tab으로 바로 돌아와야 합니다. Enter로 열면 Tab 순서가 `Zoom → Grid → Image credit`이고, `Grid`에서 Space로 체크 상태가 바뀌어야 합니다. `Photo tools`로 돌아와 Space로 닫은 뒤에도 같은 순서로 건너뛰는지 확인하세요.
