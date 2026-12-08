"""Build one untouched generated ChartScreen in the common host and execute its UI tests."""
import argparse
import signal
import shutil
import subprocess
import tempfile
from pathlib import Path

here = Path(__file__).resolve().parent
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("source", type=Path)
parser.add_argument("device", help="Available iOS simulator UDID")
parser.add_argument("result", type=Path, help="New .xcresult output path")
parser.add_argument("--preferences", action="store_true",
                    help="Run on a simulator with Reduce Motion and Reduce Transparency already enabled")
parser.add_argument("--record", type=Path,
                    help="Record the simulator during the standard disclosure test to a new .mov file")
args = parser.parse_args()
if args.record and (args.preferences or args.record.exists()):
    parser.error("--record needs a new path and the standard disclosure test")
example = here.parents[2] / "skills/apple-native-design/examples/viewer"
with tempfile.TemporaryDirectory(prefix="chart-host-") as temp:
    work = Path(temp)
    shutil.copytree(example / "PhotoStudy.xcodeproj", work / "PhotoStudy.xcodeproj",
                    ignore=shutil.ignore_patterns("xcuserdata", "project.xcworkspace"))
    # The shared project expects a catalog. Supply only its empty root, never the viewer.
    (work / "Assets.xcassets").mkdir()
    shutil.copy(example / "Assets.xcassets/Contents.json", work / "Assets.xcassets")
    (work / "PhotoViewer.swift").write_text(args.source.read_text() + "\n" + (here / "Host.swift").read_text())
    suite = "PreferenceTests.swift" if args.preferences else "TrialTests.swift"
    shutil.copy(here / suite, work / "ViewerTests.swift")
    cmd = ["xcodebuild", "-quiet", "-project", "PhotoStudy.xcodeproj", "-scheme", "PhotoStudy",
           "-destination", "id=" + args.device, "-parallel-testing-enabled", "NO",
           "-derivedDataPath", str(work / "build"), "-resultBundlePath", str(args.result.resolve()), "test"]
    recorder = None
    if args.record:
        cmd.insert(-1, "-only-testing:PhotoStudyTests/TrialTests/testDisclosureAndIndependentState")
        recorder = subprocess.Popen(["xcrun", "simctl", "io", args.device, "recordVideo",
                                     "--codec=h264", str(args.record.resolve())])
    try:
        code = subprocess.run(cmd, cwd=work).returncode
    finally:
        if recorder is not None:
            recorder.send_signal(signal.SIGINT)
            recorder.wait()
    raise SystemExit(code)
