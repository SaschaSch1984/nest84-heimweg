#!/bin/bash
set -eu
exec 8> "$PWD/heim810-gfx.lock"
flock 8
dir="$(mktemp -d "$PWD/xorg.XXXXXXXX")"
num=$(( 300 + RANDOM % 1000 ))
export DISPLAY="127.0.0.1:$num" XAUTHORITY="$dir/auth" LIBGL_ALWAYS_SOFTWARE=1 XDG_RUNTIME_DIR="$dir" LP_NUM_THREADS=3
touch "$XAUTHORITY"
xauth -f "$XAUTHORITY" add "$DISPLAY" . "$(mcookie)"
cp "$(dirname "$0")/xorg.conf" "$dir/xorg.conf"
/usr/lib/xorg/Xorg ":$num" -nolisten unix -nolisten local -listen tcp -auth "$XAUTHORITY" -config "$dir/xorg.conf" -logfile "$dir/logx" -noreset -novtswitch -sharevts >"$dir/out" 2>&1 &
id_x=$!
trap 'kill "$id_x" 2>/dev/null||true; rm -rf "$dir"' EXIT
sleep .45
xdpyinfo >/dev/null || { tail -12 "$dir/out";exit 1; }
"$@"
