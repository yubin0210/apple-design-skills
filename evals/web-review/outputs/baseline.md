**닫힌 도구 막대에 보이지 않는 탭 정지점이 두 곳 있습니다.** 페이지를 새로 열고 `Photo tools`에서 Tab을 누르면 초점이 숨겨진 `Zoom`, `Grid`를 차례로 거쳐 세 번째에야 `Image credit`에 도달합니다. 두 번째 정지점에서 Space를 누르면 보이지 않는 상태로 격자 설정도 바뀝니다.

- **최소 수정** — 패널의 초기 `class="closed"`를 `hidden`으로 바꾸고 토글할 때 `panel.hidden = !panel.hidden`을 실행합니다. 같은 핸들러에서 `aria-expanded`를 `String(!panel.hidden)`으로 갱신합니다. 닫힌 컨트롤이 탭 순서와 접근성 트리에서 함께 빠집니다.
- **확인** — 닫힌 상태에서 Tab과 Shift+Tab으로 `Photo tools`와 `Image credit` 사이를 한 번에 오가는지 봅니다. 버튼에서 Enter로 열고 Tab으로 `Zoom → Grid → Image credit` 순서와 초점 표시를 확인합니다. Shift+Tab으로 버튼에 돌아와 Space로 닫은 뒤 같은 검사를 반복합니다.
