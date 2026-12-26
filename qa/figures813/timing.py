#!/usr/bin/env python3
"""Pool timings in microseconds across two ABBA runs. Print in milliseconds."""
from pathlib import Path
from statistics import mean
from math import ceil
import argparse
import json


def load(path):
    rows = {}
    for line in path.read_text().splitlines():
        if line.startswith("METRIC "):
            data = json.loads(line[7:])
            if data["scenario"] in rows or data["warm"] != 72 or data["n"] != 180:
                raise ValueError(f"Bad sample count or repeated scene in {path.name}")
            rows[data["scenario"]] = data
    return rows


def summary(samples):
    if len(samples) != 360:
        raise ValueError("Both runs required")
    values = sorted(x * .001 for x in samples)
    return mean(values), values[ceil(.95 * len(values)) - 1], values[-1]


def calculate(folder):
    groups = {k: [load(folder/f"{k}-{s}.log") for s in ("c", "d")] for k in ("base", "work")}
    for scene in ("day", "rain", "reduced"):
        if len({r[scene]["final_z"] for group in groups.values() for r in group}) != 1:
            raise ValueError("Mismatched market route")
        for version, pair in groups.items():
            a, b = [v[scene] for v in pair]
            loop = summary(a["raw_loop_us"] + b["raw_loop_us"])
            script = summary(a["raw_script_us"] + b["raw_script_us"])
            peak = max(a["static_peak_MiB"], b["static_peak_MiB"])
            yield scene, version, (*loop, *script, peak)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path)
    print("Scene Variant    Loop(avg,p95,max) ms    Main(avg,p95,max) ms    Peak MiB")
    for title, build, row in calculate(parser.parse_args().folder):
        print(f"{title} {build}", *(f"{value:.3f}" for value in row))
