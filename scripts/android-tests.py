#!/usr/bin/env python3
"""Run the platform-neutral unit tests on an Android device or emulator.

The same test suites that run on iOS (test plan UnitTests) and on the Mac
(`swift test`) are built with the Swift SDK for Android and executed on a
connected device through `skip android test`, for all three Android apps:

  BakePlannerCore                 logic of BakePlanner, CookPlanner, CremePlanner
  Android/BakePlannerStorage      BakePlanner's SQLite storage
  CookPlanner/CookPlannerStorage  CookPlanner's SQLite storage
  CarePlanner/CarePlannerStorage  CremePlanner's SQLite storage

As on iOS the run is pinned to German and Berlin time (LANG, TZ), so texts
and dates read the same everywhere.

Usage:
  python3 scripts/android-tests.py                 # all suites, first device
  python3 scripts/android-tests.py --serial <id>   # a given device
  python3 scripts/android-tests.py --only core     # one suite (core, bake, cook, care)
  python3 scripts/android-tests.py --mac           # also `swift test` on the Mac

Needs the Android SDK in ~/Library/Android/sdk (or ANDROID_HOME) and Skip.
Exit code 0 only when every suite passed.
"""

import argparse
import os
import re
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

SUITES = [
    ("core", "BakePlannerCore"),
    ("bake", "Android/BakePlannerStorage"),
    ("cook", "CookPlanner/CookPlannerStorage"),
    ("care", "CarePlanner/CarePlannerStorage"),
]

# The iOS test plans pin de/DE and Europe/Berlin; the Android run does too.
TEST_ENV = ["LANG=de_DE.UTF-8", "TZ=Europe/Berlin"]

SUMMARY = re.compile(r"Test run with (\d+) tests? in (\d+) suites? (passed|failed)")


def android_home() -> Path:
    return Path(os.environ.get("ANDROID_HOME", Path.home() / "Library/Android/sdk"))


def adb_path() -> Path:
    adb = android_home() / "platform-tools" / "adb"
    if not adb.exists():
        sys.exit(f"adb not found at {adb}; set ANDROID_HOME")
    return adb


def first_device(adb: Path) -> str:
    output = subprocess.run([str(adb), "devices"], capture_output=True, text=True, check=True).stdout
    devices = [line.split()[0] for line in output.splitlines()[1:] if line.strip().endswith("device")]
    if not devices:
        sys.exit("No Android device or emulator connected (adb devices is empty). "
                 "Connect the Pixel over USB or start an emulator.")
    return devices[0]


def summary(output: str) -> str:
    matches = SUMMARY.findall(output)
    if not matches:
        return "no Swift Testing summary"
    tests, suites, result = matches[-1]
    return f"{tests} tests in {suites} suites {result}"


def failures(output: str) -> list[str]:
    return [line for line in output.splitlines() if line.startswith("✘") and "recorded an issue" in line]


def run_android(path: str, adb: Path, serial: str, log_dir: Path) -> bool:
    # A login shell, so Skip finds the Android NDK and Swift SDK as in Xcode.
    command = (f"ANDROID_HOME='{android_home()}' skip android test --adb '{adb}' --android-serial '{serial}' "
               + " ".join(f"--env {value}" for value in TEST_ENV))
    started = time.time()
    result = subprocess.run(["zsh", "-lc", command], cwd=ROOT / path, capture_output=True, text=True)
    output = result.stdout + result.stderr
    log = log_dir / (Path(path).name + "-android.log")
    log.write_text(output)
    passed = result.returncode == 0
    print(f"{'✓' if passed else '✗'} Android  {path}: {summary(output)} ({time.time() - started:.0f} s)")
    if not passed:
        for line in failures(output)[:20] or output.strip().splitlines()[-15:]:
            print(f"    {line[:300]}")
        print(f"    full log: {log}")
    return passed


def run_mac(path: str, log_dir: Path) -> bool:
    started = time.time()
    result = subprocess.run(["swift", "test"], cwd=ROOT / path, capture_output=True, text=True)
    output = result.stdout + result.stderr
    log = log_dir / (Path(path).name + "-mac.log")
    log.write_text(output)
    passed = result.returncode == 0
    print(f"{'✓' if passed else '✗'} Mac      {path}: {summary(output)} ({time.time() - started:.0f} s)")
    if not passed:
        for line in failures(output)[:20] or output.strip().splitlines()[-15:]:
            print(f"    {line[:300]}")
        print(f"    full log: {log}")
    return passed


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--serial", help="adb serial of the device (default: the first connected one)")
    parser.add_argument("--only", choices=[key for key, _ in SUITES], action="append",
                        help="run only this suite (may be given more than once)")
    parser.add_argument("--mac", action="store_true", help="also run `swift test` on the Mac")
    parser.add_argument("--log-dir", default="/tmp/android-tests", help="where the full logs go")
    args = parser.parse_args()

    suites = [(key, path) for key, path in SUITES if not args.only or key in args.only]
    adb = adb_path()
    serial = args.serial or first_device(adb)
    log_dir = Path(args.log_dir)
    log_dir.mkdir(parents=True, exist_ok=True)
    print(f"Device {serial}, {', '.join(TEST_ENV)}")

    results = []
    for _, path in suites:
        if args.mac:
            results.append(run_mac(path, log_dir))
        results.append(run_android(path, adb, serial, log_dir))
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())
