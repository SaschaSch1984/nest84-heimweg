set -eu
mkdir -p "$PWD/runtime" "$PWD/out"
export RESULTS="$PWD/out"
for n in 2 0; do
	id="P14_$n"
	run="$(mktemp -d "$PWD/runtime/$id.XXXXXXXX")"
	export XDG_DATA_HOME="$run/data" XDG_CONFIG_HOME="$run/config" XDG_CACHE_HOME="$run/cache" HOME="$run/home" TMPDIR="$run" MESA_SHADER_CACHE_DIR="$run/mesa"
	timeout 120 godot --audio-driver Dummy --path "$PWD/probe" --script "$PWD/p14.gd" -- "$n" >"out/$id.log" 2>&1 || { tail -16 "out/$id.log";exit 1; }
	if grep -m5 -E 'ERROR:|^SCRIPT ERROR|FAIL' "out/$id.log";then exit 2;fi
	tail -5 "out/$id.log"
	rm -rf -- "$run"
done
