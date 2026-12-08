const byId = id => document.getElementById(id);
const image = byId("photo");
const tools = byId("disclose");
const actions = byId("actions");
const dialog = document.querySelector("dialog");
const draft = byId("draft");
const caption = byId("caption");

tools.addEventListener("click", () => {
  actions.hidden = !actions.hidden;
  tools.setAttribute("aria-expanded", String(!actions.hidden));
});
tools.parentElement.addEventListener("keydown", event => {
  if (event.key === "Escape" && !actions.hidden) {
    event.preventDefault();
    actions.hidden = true;
    tools.setAttribute("aria-expanded", "false");
    tools.focus();
  }
});
function togglePressed(button) {
  const pressed = button.getAttribute("aria-pressed") !== "true";
  button.setAttribute("aria-pressed", String(pressed));
  return pressed;
}
byId("zoom").addEventListener("click", event => {
  image.classList.toggle("enlarged", togglePressed(event.currentTarget));
});
byId("favorite").addEventListener("click", event => togglePressed(event.currentTarget));

byId("edit").addEventListener("click", () => {
  draft.value = caption.textContent;
  draft.setCustomValidity("");
  dialog.showModal();
});
byId("cancel").addEventListener("click", () => dialog.close());
dialog.addEventListener("close", () => byId("edit").focus());
draft.addEventListener("input", () => draft.setCustomValidity(""));
byId("form").addEventListener("submit", event => {
  if (!draft.value.trim()) {
    event.preventDefault();
    draft.setCustomValidity("Enter a caption.");
    draft.reportValidity();
    return;
  }
  caption.textContent = draft.value.trim();
});
