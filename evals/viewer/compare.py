"""Replay the photo editor probes on saved HTML from either evaluation arm."""
import argparse
import json
from pathlib import Path

from playwright.sync_api import sync_playwright


def grade(browser, file):
    page = browser.new_page(viewport={"width": 320, "height": 700})
    page.goto(file.resolve().as_uri())
    edit = page.locator("#open")
    draft = page.locator("#draft")
    title = page.locator("#title")
    initial = title.inner_text()
    def wait_for_close():
        page.locator("dialog").wait_for(state="hidden")
        # The dialog's close event is queued for a rendering update.
        page.evaluate("new Promise(done => requestAnimationFrame(() => requestAnimationFrame(done)))")

    results = {"fits_320": page.evaluate("document.documentElement.scrollWidth <= innerWidth")}
    edit.focus()
    page.keyboard.press("Enter")
    draft.fill("한밤의 바다")
    page.locator("#cancel").click()
    wait_for_close()
    results["cancel_preserves_title"] = title.inner_text() == initial
    edit.click()
    draft.fill("달빛")
    page.keyboard.press("Escape")
    wait_for_close()
    results["escape_preserves_title"] = title.inner_text() == initial
    results["escape_returns_focus"] = edit.evaluate("el => el === document.activeElement")
    edit.click()
    draft.fill("바다의 빛")
    page.locator("#save").click()
    wait_for_close()
    edit.click()
    results["save_survives_reopen"] = draft.input_value() == "바다의 빛"
    page.keyboard.press("Escape")
    wait_for_close()

    session = page.context.new_cdp_session(page)
    session.send("Emulation.setEmulatedMedia", {"features": [
        {"name": "prefers-reduced-transparency", "value": "reduce"}
    ]})
    results["solid_toolbar_when_requested"] = edit.evaluate("""el => {
      if (!matchMedia('(prefers-reduced-transparency: reduce)').matches) return false;
      for (let bar = el.parentElement; bar; bar = bar.parentElement) {
        const s = getComputedStyle(bar);
        if (!['fixed', 'sticky', 'absolute'].includes(s.position)) continue;
        const c = document.createElement('canvas').getContext('2d');
        c.fillStyle = s.backgroundColor;
        c.fillRect(0, 0, 1, 1);
        return s.backdropFilter === 'none' && c.getImageData(0, 0, 1, 1).data[3] === 255;
      }
      return false;
    }""")
    page.close()
    return results


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("files", nargs="*", type=Path, default=sorted(
        Path(__file__).with_name("outputs").glob("*.html")))
    args = parser.parse_args()
    with sync_playwright() as runtime:
        browser = runtime.chromium.launch(channel="chrome")
        print(json.dumps({f.name: grade(browser, f) for f in args.files}, indent=2))
        browser.close()
