extends Node3D
# Der Zellursprung ist die Identität. Nur die Hofgeometrie ist intern versetzt.
@onready var a02_data: Dictionary = $a02_hof.a02_data
@onready var a02_worker: Node3D = $a02_hof.a02_worker

func a02_set_state(hour: int, reduced: bool, closed: bool) -> void:
	$a02_hof.a02_set_state(hour,reduced,closed)

func a02_talk(point: Vector3) -> String:
	var local := to_local(point)
	if local.distance_to(Vector3(-128,40,74)) < 2.5:
		return "Steg gesperrt. Oben bleibt die Fahrbahn frei." if $a02_hof.a02_closed else "Unterer Steg · Acht Meter über dir rollen die Wagen."
	if local.distance_to(Vector3(-2814,36,1018)) < 2.5:
		return "Steinlager · Bau- und Botenposten. Übergabe am Werkbrett."
	return $a02_hof.a02_talk(point)
