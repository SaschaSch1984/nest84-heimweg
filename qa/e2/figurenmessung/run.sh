set -eu
mkdir -p "$PWD/runtime" "$PWD/out"
export RESULTS="$PWD/out"
for gate in "$@"; do
 for n in 0 2 16; do
	id="$gate"_"$n"
	run="$(mktemp -d "$PWD/runtime/$id.XXXXXXXX")"
	export XDG_DATA_HOME="$run/data" XDG_CONFIG_HOME="$run/config" XDG_CACHE_HOME="$run/cache" HOME="$run/home" TMPDIR="$run" MESA_SHADER_CACHE_DIR="$run/mesa"
	timeout 80 godot --audio-driver Dummy --path "$PWD/probe" --script "$PWD/nahtbild.gd" -- "$gate" "$n" >"out/$id.log" 2>&1 || { head -16 "out/$id.log";exit 1; }
	if grep -m5 -E 'ERROR:|^SCRIPT ERROR|FAIL' "out/$id.log";then exit 2;fi
	tail -3 "out/$id.log"
	rm -rf -- "$run"
 done
done
