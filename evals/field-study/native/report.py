"""Summarize one Xcode run and optionally export its expanded chart preview."""
import argparse
import json
import subprocess
import tempfile
from pathlib import Path

from PIL import Image, ImageChops


def apple_json(*args):
    raw = subprocess.check_output(["xcrun", "xcresulttool", *args])
    return json.loads(raw)


def changed(a, b):
    # Ignore the status bar and home indicator, whose pixels can vary with time.
    width, height = a.size
    region = (0, int(height * .07), width, int(height * .92))
    diff = ImageChops.difference(a.crop(region), b.crop(region)).convert("L")
    return sum(diff.histogram()[16:])


def report(bundle, preview):
    summary = apple_json("get", "test-results", "summary", "--path", str(bundle))
    device = summary["devicesAndConfigurations"][0]["device"]
    result = {key: summary[key] for key in ("passedTests", "failedTests", "skippedTests")}
    result["runtime"] = device["osVersion"]
    result["failures"] = [x["failureText"] for x in summary["testFailures"]]
    with tempfile.TemporaryDirectory() as temp:
        out = Path(temp)
        subprocess.run(["xcrun", "xcresulttool", "export", "attachments", "--path", str(bundle),
                        "--output-path", temp], stdout=subprocess.DEVNULL, check=True)
        images = {}
        for case in json.loads((out / "manifest.json").read_text()):
            for attachment in case["attachments"]:
                name = attachment["suggestedHumanReadableName"].split("_")[0]
                path = out / attachment["exportedFileName"]
                if name == "Chart and opener in screen points":
                    result["geometry"] = path.read_text()
                elif name in ("chart-off", "chart-lines", "chart-both", "expanded", "reduced"):
                    images[name] = Image.open(path).convert("RGB")
        if {"chart-off", "chart-lines", "chart-both"} <= images.keys():
            result["changed_pixels_off_to_lines"] = changed(images["chart-off"], images["chart-lines"])
            result["changed_pixels_lines_to_names"] = changed(images["chart-lines"], images["chart-both"])
        if preview:
            key = "expanded" if "expanded" in images else "reduced"
            image = images[key]
            image.thumbnail((340, 690))
            image.save(preview, quality=83)
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("bundle", type=Path)
    parser.add_argument("--preview", type=Path)
    args = parser.parse_args()
    print(json.dumps(report(args.bundle, args.preview), indent=2))
