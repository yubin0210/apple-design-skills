"""Replay independent chart and keyboard probes in locally installed Chrome."""
import argparse
import io
import json
from pathlib import Path

from PIL import Image, ImageChops
from playwright.sync_api import sync_playwright


def state(control):
    return control.evaluate("""el => {
        if (el.matches('input[type=checkbox]')) return el.checked;
        return ['aria-pressed', 'aria-checked'].map(key => el.getAttribute(key)).includes('true');
    }""")


def screenshot(page, surface=None):
    page.mouse.move(0, 0)
    page.evaluate("new Promise(done => requestAnimationFrame(() => requestAnimationFrame(done)))")
    target = surface if surface is not None else page
    return Image.open(io.BytesIO(target.screenshot(animations="disabled"))).convert("RGB")


def changed(a, b):
    difference = ImageChops.difference(a, b)
    return sum(count for rgb, count in zip(range(256), difference.convert("L").histogram()) if rgb > 15)


def check(browser, path, captures):
    page = browser.new_page(viewport={"width": 320, "height": 640}, reduced_motion="reduce")
    page.set_default_timeout(3500)
    page.goto(path.resolve().as_uri())
    tools, lines, names = [page.locator("#" + ident) for ident in ("tools", "lines", "names")]
    chart = page.locator('svg[role="img"], canvas').first
    result = {"initially_collapsed": tools.get_attribute("aria-expanded") == "false"
              and not lines.is_visible() and not names.is_visible()}
    tools.focus()
    off = screenshot(page, chart)
    tools.press("Enter")
    result["keyboard_opens"] = tools.get_attribute("aria-expanded") == "true"
    result["layers_initially_off"] = not state(lines) and not state(names)
    visited = set()
    for _ in range(12):
        page.keyboard.press("Tab")
        visited.add(page.evaluate("document.activeElement.id"))
        if {"lines", "names"} <= visited:
            break
    result["both_in_tab_order"] = {"lines", "names"} <= visited
    lines.focus()
    lines.press("Space")
    result["independent_lines"] = state(lines) and not state(names)
    lines.press("Escape")
    result["escape_and_focus"] = (not lines.is_visible() and not names.is_visible()
                                   and tools.evaluate("el => el === document.activeElement"))
    if lines.is_visible():
        tools.click()
    line_image = screenshot(page, chart)
    tools.click()
    result["retains_lines"] = state(lines) and not state(names)
    names.focus()
    names.press("Space")
    result["independent_names"] = state(lines) and state(names)
    tools.click()
    both = screenshot(page, chart)
    result["lines_changed_pixels"] = changed(off, line_image)
    result["names_changed_pixels"] = changed(line_image, both)
    tools.click()
    result["retains_both"] = state(names) and state(lines)
    if captures:
        captures.mkdir(exist_ok=True, parents=True)
        screenshot(page).save(captures / (path.stem + ".png"))
    session = page.context.new_cdp_session(page)
    session.send("Emulation.setEmulatedMedia", {"features": [
        {"name": "prefers-reduced-transparency", "value": "reduce"},
        {"name": "prefers-reduced-motion", "value": "reduce"}
    ]})
    assert page.evaluate("matchMedia('(prefers-reduced-transparency: reduce)').matches")
    # Include the active layer controls as well as the opener and their ancestors.
    result["unblurred_controls_with_reduced_transparency"] = page.evaluate("""() =>
      ['tools','lines','names'].every(id => {
        for(let el=document.getElementById(id); el; el=el.parentElement) {
          if(getComputedStyle(el).backdropFilter !== 'none') return false;
        }
        return true;
      })""")
    # Emulate a larger default font. Use the full page scroll bounds and each target's reachability.
    def control_font():
        return tools.evaluate("el => parseFloat(getComputedStyle(el).fontSize)")
    result["opener_font_px_before"] = control_font()
    page.add_style_tag(content="html { font-size: 200% !important; }")
    result["opener_font_px_after"] = control_font()
    result["overflow_px"] = page.evaluate("Math.max(0, document.documentElement.scrollWidth - innerWidth)")
    result["large_text_reflow"] = result["overflow_px"] == 0
    for ident in ("lines", "names", "tools"):
        el = page.locator("#" + ident)
        el.scroll_into_view_if_needed()
        el.click(trial=True)
    result["large_text_targets_reachable"] = True
    page.close()
    return result


if __name__ == "__main__":
    opts = argparse.ArgumentParser(description=__doc__)
    opts.add_argument("files", nargs="+", type=Path)
    opts.add_argument("--captures", type=Path)
    args = opts.parse_args()
    with sync_playwright() as runtime:
        browser = runtime.chromium.launch(channel="chrome")
        results = {file.stem: check(browser, file, args.captures) for file in args.files}
        print(json.dumps(results, indent=2))
        browser.close()
