set -eu
mkdir -p "$PWD/runtime" "$PWD/out"
for id in "$@"; do
	mode=${id%[0-9]}
	export RESULTS="$PWD/out/$id"
	mkdir "$RESULTS"
	run="$(mktemp -d "$PWD/runtime/$id.XXXXXXXX")"
	export XDG_DATA_HOME="$run/data" XDG_CONFIG_HOME="$run/config" XDG_CACHE_HOME="$run/cache" HOME="$run/home" TMPDIR="$run" MESA_SHADER_CACHE_DIR="$run/mesa"
	timeout 100 godot --audio-driver Dummy --path "$PWD/probe" --script "$PWD/p14.gd" -- "2" "$mode" >"$RESULTS/probe.log" 2>&1 || { tail -16 "$RESULTS/probe.log";exit 1; }
	if grep -m5 -E 'ERROR:|^SCRIPT ERROR|FAIL' "$RESULTS/probe.log";then exit 2;fi
	tail -8 "$RESULTS/probe.log"
	rm -rf -- "$run"
done
