#!/usr/bin/env bash
# From the project root on an existing X11 display with Godot 4.8 and an imported project:
# OST_D=15775 OST_BILDER=3 OST_PHOTO=1 bash qa/ost/stellung/run.sh /absolute/path/to/empty/output
# For one still at the window, use OST_D=15811.255774 OST_FRAMES=0 OST_BILDER=1.
set -euo pipefail
qa="$(cd "$(dirname "$0")" && pwd)"
top="$(cd "$qa/../../.." && pwd)"
: "${DISPLAY:?X11-Anzeige erforderlich}"
mkdir -p "${1:?Bildordner erforderlich}"
out="$(cd "$1" && pwd)"
if compgen -G "$out/Ost_*.png" >/dev/null;then echo 'Bitte einen freien Bildordner wählen.' >&2;exit 2;fi
t="$(mktemp -d /tmp/heim-test.XXXXXXXX)"
trap 'rm -rf -- "$t"' EXIT
export XDG_DATA_HOME="$t/data" XDG_CONFIG_HOME="$t/config" XDG_CACHE_HOME="$t/cache"
export OST_D="${OST_D:-15775}" OST_FRAMES="${OST_FRAMES:-30}" OST_BILDER="${OST_BILDER:-3}" OST_PHOTO="${OST_PHOTO:-0}"
cmd=(--path "$top/game")
if [[ -n "${2:-}" ]];then
    test -f "$2"
    cmd=(--main-pack "$(realpath "$2")")
fi
for phase in seed render;do
    options=(--headless)
    if [[ "$phase" = render ]];then
        options=(--display-driver x11 --rendering-method gl_compatibility --rendering-driver opengl3 --resolution "${OST_SIZE:-1280x720}")
    fi
    timeout "${OST_TIMEOUT:-420}" godot "${options[@]}" --audio-driver Dummy "${cmd[@]}" --script "$qa/stellung.gd" -- "$phase" "$out" 2>&1 | tee "$t/$phase.log"
    if grep -m5 -E '^FAIL |ERROR:' "$t/$phase.log";then exit 2;fi
done
grep -q '^FIXTURE pid=' "$t/seed.log"
grep -q '^RENDER frames=' "$t/render.log"
