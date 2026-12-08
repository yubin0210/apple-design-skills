"""Exercise the bundled web demo in a locally installed Chrome."""
from pathlib import Path

from playwright.sync_api import expect, sync_playwright

ROOT = Path(__file__).resolve().parents[1]
INTRO = ROOT / "skills/apple-web-design/examples/viewer/index.html"

with sync_playwright() as runtime:
    browser = runtime.chromium.launch(channel="chrome")
    for width in (320, 390, 1280):
        page = browser.new_page(viewport={"width": width, "height": 800})
        page.goto(INTRO.as_uri())
        assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
        page.get_by_role("link", name="Open photo viewer").click()
        assert page.locator("#photo").evaluate("img => img.complete && img.naturalWidth > 0")
        tools = page.get_by_role("button", name="Tools")
        tools.focus()
        page.keyboard.press("Enter")
        zoom = page.get_by_role("button", name="Zoom")
        page.keyboard.press("Tab")
        expect(zoom).to_be_focused()
        page.keyboard.press("Space")
        expect(zoom).to_have_attribute("aria-pressed", "true")
        page.get_by_role("button", name="Favorite").click()
        expect(page.get_by_role("button", name="Favorite")).to_have_attribute("aria-pressed", "true")
        zoom.focus()
        page.keyboard.press("Escape")
        expect(tools).to_be_focused()
        expect(tools).to_have_attribute("aria-expanded", "false")
        expect(zoom).to_be_hidden()
        tools.click()
        expect(zoom).to_have_attribute("aria-pressed", "true")
        tools.click()

        edit = page.get_by_role("button", name="Edit caption")
        for dismissal in ("Escape", "Cancel", "Save"):
            edit.click()
            field = page.get_by_label("Caption", exact=True)
            field.fill("Earth study")
            if dismissal == "Escape":
                page.keyboard.press("Escape")
            else:
                page.get_by_role("button", name=dismissal, exact=True).click()
            expect(edit).to_be_focused()
            expect(page.locator("#caption")).to_have_text("Earth study" if dismissal == "Save" else "The Blue Marble")

        page.emulate_media(reduced_motion="reduce")
        assert page.locator("#photo").evaluate("e => getComputedStyle(e).transitionDuration === '0s'")
        session = page.context.new_cdp_session(page)
        session.send("Emulation.setEmulatedMedia", {"features": [
            {"name": "prefers-reduced-transparency", "value": "reduce"}
        ]})
        assert page.locator(".tools").evaluate("""el =>
            matchMedia('(prefers-reduced-transparency: reduce)').matches &&
            getComputedStyle(el).backdropFilter === 'none' &&
            getComputedStyle(el).backgroundColor === 'rgb(32, 38, 39)'""")
        assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
        page.go_back()
        expect(page.get_by_role("link", name="Open photo viewer")).to_be_visible()
        page.close()
        print(f"{width}px passed")
    print("Chrome", browser.version)
    browser.close()
