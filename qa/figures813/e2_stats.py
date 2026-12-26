#!/usr/bin/env python3
"""Compare two e2_bench.sh folders and validate like-for-like input."""
import argparse
import csv
import json
from math import ceil
from pathlib import Path
from statistics import mean

BANDS = [name + "_" + detail for detail in ("normal", "reduced")
         for name in ("near", "mid", "far")]
PROFILE = ("adapter", "driver", "method", "engine", "cpu", "threads", "display",
           "count", "viewport", "version", "cast", "hero", "warm", "samples", "step")
CONTROLS = ("depth", "reduced", "anchors", "camera", "bands", "phase")


def stats(samples, scale=.001):
    values = sorted(x * scale for x in samples)
    return [round(v, 3) for v in (mean(values), values[ceil(.95 * len(values)) - 1], values[-1])]


def bundle(prefix):
    return [prefix + "_" + stat for stat in ("mean", "p95", "max")]


def save(path, headings, data):
    with path.open("x", encoding="utf-8", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(headings)
        writer.writerows([[round(v, 3) if isinstance(v, float) else v for v in row]
                          for row in data])


def require(ok, message):
    if not ok:
        raise ValueError(message)


def load(folder, n, expected):
    path = folder / ("n%d.json" % n)
    log = path.with_suffix(".log").read_text(encoding="utf-8")
    require("BENCH_E2 n=%d errors=0" % n in log and "ERROR:" not in log and
            "FAIL" not in log, str(path) + " Godot errors")
    info = json.loads(path.read_text(encoding="utf-8"))
    require(info["errors"] == 0 and info["count"] == n and info["variant"] == expected
            and info["version"] == "0.8.16" and info["method"] == "gl_compatibility"
            and info["display"] != "headless" and info["adapter"] and info["warm"] == 10
            and info["samples"] == 30 and len(info["rebuilds"]) == 12
            and set(info["bands"]) == set(BANDS), str(path) + " unexpected case")
    return info


def analyse(d, builds, bands):
    first = d["first"]
    pre_kib = d["initial"]["VmRSS"]
    builds.append([
        d["variant"], d["count"], first["us"] * .001, first["attach_us"] * .001,
        first["pose_us"] * .001, first["draw_us"] * .001, *first["counters"],
        round(pre_kib/1024, 3), round(first["memory"]["VmRSS"]/1024, 3),
        round(first["bytes"]/2**20, 3),
        *stats(b["us"] for b in d["rebuilds"]),
        round(mean(b["bytes"] for b in d["rebuilds"])/2**20, 3),
        d["reattach_us"] * .001, d["bands"]["near_normal"]["head_meshes"]])
    for key in BANDS:
        case = d["bands"][key]
        raw = case["frames"]
        require(len(raw) == d["warm"] + d["samples"] and
                all(len(v) == 4 and 0 < v[1] <= v[0] and v[2] > 0 and v[3] > 0
                    for v in raw), "invalid timings or draw counters " + key)
        warm = raw[d["warm"]:]
        interval, pose, calls, prim = zip(*warm)
        bands.append([d["variant"], d["count"], key, case["depth"], *case["bands"],
                      len(warm), round(raw[0][0]/1000, 3), *stats(interval), *stats(pose),
                      *stats(calls, 1), *stats(prim, 1),
                      round(case["memory"]["VmRSS"]/1024, 3),
                      round(case["memory"]["VmHWM"]/1024, 3),
                      round(case["memory"]["static_bytes"]/2**20, 3)])


def table(builds, bands):
    def triplet(vals):
        return " / ".join(f"{v:.3f}".replace(".", ",") for v in vals)

    def dec(v):
        return f"{v:.3f}".replace(".", ",")

    lines = ["# Personenprobe in Godot 4.8 · 0.8.16 E2",
             "", "## Erstaufbau und Wiederholungen", "",
             "Pro Gruppengröße und Fassung startet ein eigener Prozess mit frischen "
             "Godot- und Mesa-Cacheordnern. Der erste Aufbau umfasst setup, Ausrüstung "
             "und die Zuweisung des Wachenstils. Der Anschluss des Bewegungstreibers "
             "und der Wache folgt getrennt. Das erste gezeichnete Bild enthält die "
             "erste Pose und mögliche Shaderkompilierung. Danach werden dieselben Modelle "
             "zwölfmal im selben Prozess neu aufgebaut. Alle Zeiten in Millisekunden. "
             "Die drei Werte geben Mittelwert, p95 und Maximum an. Bei zwölf Wiederholungen entspricht p95 dem Maximum. Der 17er-Aufbau verwendet die E1-Besetzung, startet hier jedoch ohne vorherige Einzelprobe der Spielfigur.", "",
             "| Fassung | Anzahl | Erster Aufbau | Anschluss | Erstes Bild | Wiederaufbau | RSS nach Erstbild in MiB |",
             "|---|---:|---:|---:|---:|---|---:|"]
    for row in builds:
        v = "E2" if row[0] == "base" else "Ausbau"
        lines.append(f"| {v} | {row[1]} | {dec(row[2])} | {dec(row[3])} | "
                     f"{dec(row[5])} | {triplet(row[11:14])} | {dec(row[9])} |")
    lines += ["", "## Animierte Figuren im Grafikfenster", "",
              "Nach zehn Aufwärmbildern je Kamera folgen 30 Messbilder mit festen "
              "Animationsschritten zu 1/60 s. Die Bildzeit misst reale Abstände zwischen "
              "frame_post_draw-Signalen, einschließlich CPU-Arbeit und kleiner Messkosten. "
              "Die Pose ist darin enthalten. Sie umfasst Aufstellung, Schritt und Pose. "
              "Die Zahlen gelten für eine kontrollierte Bühne mit Originalfiguren ohne "
              "Gelände, KI oder Kampf. Die Spielfigur bleibt auf der Nahstufe. Die mittlere "
              "Kamera folgt den abweichenden Grenzen des reduzierten Profils. Einzelne "
              "Bilder werden außerhalb der Messintervalle aus dem Viewport ausgelesen. "
              "Die Zähler stammen direkt vom sichtbaren Viewport. Der RSS umfasst "
              "die gesamte Anwendung samt Software-Renderer. Der Treiber unterstützt "
              "das Umschalten von VSync in dieser Prüfung nicht.", "",
              "| Fassung | Anzahl | Profil | Stufe | Bildzeit in ms | Pose in ms | Ø Draw Calls | Ø Primitive | RSS in MiB |",
              "|---|---:|---|---|---|---|---:|---:|---:|"]
    for row in sorted(bands, key=lambda x: (x[1], BANDS.index(x[2]), x[0])):
        v = "E2" if row[0] == "base" else "Ausbau"
        level, mode = row[2].split("_")
        near = {"near":"Nah","mid":"Mittel","far":"Fern"}[level]
        label = "Normal" if mode == "normal" else "Reduziert"
        lines.append(f"| {v} | {row[1]} | {label} | {near} | {triplet(row[9:12])} | "
                     f"{triplet(row[12:15])} | {dec(row[15])} | {dec(row[18])} | {dec(row[21])} |")
    return "\n".join(lines) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("base", type=Path)
    parser.add_argument("work", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    builds, bands = [], []
    for n in (2, 16, 17, 32):
        a = load(args.base, n, "base")
        b = load(args.work, n, "work")
        for field in PROFILE:
            require(a[field] == b[field], f"{n} mismatch {field}")
        for key in BANDS:
            for field in CONTROLS:
                require(a["bands"][key][field] == b["bands"][key][field],
                        f"{n} mismatch {key} {field}")
        for d in (a, b):
            analyse(d, builds, bands)
    args.output.mkdir()
    save(args.output / "builds.csv",
         ["variant", "people", "build_ms", "attach_ms", "first_pose_ms", "first_draw_ms",
          "first_calls", "first_primitives", "initial_RSS_MiB", "first_RSS_MiB", "build_static_MiB",
          *bundle("hot_ms"), "hot_static_MiB", "reattach_ms", "near_head_meshes"], builds)
    save(args.output / "bands.csv",
         ["variant", "people", "band", "depth_m", "near", "mid", "far", "measured",
          "entry_ms", *bundle("interval_ms"), *bundle("pose_ms"), *bundle("calls"),
          *bundle("primitives"), "RSS_MiB", "HWM_MiB", "static_MiB"], bands)
    summary = table(builds, bands)
    summary += ("\n" + d["engine"] + " · " + d["display"] + " · " + d["method"] + " · "
                + d["adapter"] + " · " + d["viewport"] + " · " + d["cpu"] + "\n")
    (args.output / "Messung.md").write_text(summary, encoding="utf-8")
    print("Validated", len(bands), "matched workload rows and", len(builds), "builds.")


if __name__ == "__main__":
    main()
