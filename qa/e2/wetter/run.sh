set -eu
mkdir -p tmp
export HOME=$PWD/tmp XDG_CACHE_HOME=$PWD/tmp/cache XDG_DATA_HOME=$PWD/tmp/data XDG_CONFIG_HOME=$PWD/tmp/config TMPDIR=$PWD/tmp
for mode in sky neu; do
 sed '/set_instance_transform(i,Transform3D(form,d))/i\			capture.append(Transform3D(form,d))' "$mode.gd" > "$mode"_check.gd
 echo 'var capture=[]' >> "$mode"_check.gd
done
timeout 35 godot --headless --path . --script test.gd
