#!/usr/bin/env python3
"""Check full paired captures. Only count the explicit OpenGL calls in render.py."""
import argparse
import csv
import json
import math
import statistics
from pathlib import Path


def require(condition, hint):
    if not condition:
        raise ValueError(hint)


def replay_calls(frame):
    skipped = {"land_water", "river810", "grove_grass", "grove_leaves"}
    shadows = sum(c[3] >= .85 and tag not in skipped
                  for _, _, (tag, c, _) in frame["rows"])
    return len(frame["rows"]) + shadows + int(frame["rain"] > .002)


def xyz(row, side):
    return [float(row[side + i]) for i in "xyz"]


def contact(rows):
    # Independent check on both builds. Select the lower ankle immediately
    # before the dialogue, cross-check with displacement during the last step.
    low = min("rl", key=lambda s: xyz(rows[43], s)[1])
    still = min("rl", key=lambda s: math.dist(xyz(rows[43], s), xyz(rows[42], s)))
    require(low == still == rows[43]["side"], "ambiguous stance")
    zero = xyz(rows[43], low)[::2]
    drift = max(math.dist(zero, xyz(r, low)[::2]) for r in rows[44:83])
    return low, drift * 1000


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("original", type=Path)
    parser.add_argument("module", type=Path)
    args = parser.parse_args()
    traces = [args.original, args.module]
    strides = []
    calls = [[], []]
    for folder in traces:
        with (folder / "stride.csv").open(encoding="utf-8") as f:
            strides.append(list(csv.DictReader(f)))
    require(all(len(s) == 126 for s in strides), "missing or extra stride rows")
    for i, (a, b) in enumerate(zip(*strides)):
        require(all(a[k] == b[k] for k in ("frame", "x", "z", "hour")), f"trajectory at {i}")
        require(int(a["frame"]) == i, "sequence")
    for label, rows in zip(("original", "module"), strides):
        foot, mm = contact(rows)
        print(f"{label} foot={foot} max_dxz_mm={mm:.8f}")
        if label == "module":
            require(mm < 3, "sliding support")
    with (traces[0]/"frames.jsonl").open() as left, (traces[1]/"frames.jsonl").open() as right:
        for i, pair in enumerate(zip(left, right, strict=True)):
            x, y = map(json.loads, pair)
            require(all(x[k] == y[k] for k in ("time", "camera", "fovy", "near", "far", "rain")),
                    f"mismatched cameras or weather at {i}")
            require(abs(x["time"] - i/24) < .00001, "playback speed")
            for target, frame in zip(calls, (x, y)):
                target.append(replay_calls(frame))
    require(len(calls[0]) == 252, "full traces required")
    print("Paired cameras, times and rain 252/252. Matched path and clock 126/126.")
    print("EGL replay calls only, excluding first 12 frames per segment")
    for name, lo, hi in (("Falk", 0, 126), ("Rain", 126, 192), ("Smith", 192, 252)):
        print(name, *(f"mean={statistics.mean(c[lo+12:hi]):.2f} max={max(c[lo+12:hi])}" for c in calls))


if __name__ == "__main__":
    main()
