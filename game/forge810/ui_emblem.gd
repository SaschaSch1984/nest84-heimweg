extends Control
## Ruhender Siegelring hinter der Vorschau. Zeichnet nur bei geänderten Daten.

const BRASS := Color("f4c778")
var metal := Color("74d5c0")

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var p := size * 0.5
	var radius := minf(size.x, size.y) * 0.44
	for i in 12:
		draw_circle(p, radius * (1.0 - i * .064), Color(metal, .011))
	for r in [radius - 6, radius + 1]:
		draw_arc(p, r, 0, TAU, 96, Color(metal, .32), 1.0, true)
	for j in 48:
		var direction := Vector2.RIGHT.rotated(j * TAU / 48.)
		if j % 12 == 0:
			var c := p + direction * radius
			var across := direction.orthogonal()
			draw_colored_polygon(PackedVector2Array([c + direction*6, c + across*3, c - direction*6, c - across*3]), BRASS)
			if j % 24 == 0:
				draw_line(c + direction * 13, c + direction * 46, Color(BRASS,.4),1,true)
		else:
			draw_line(p + direction * (radius - 1),p + direction * (radius - (8 if j % 4 == 0 else 4)),Color(metal,.6),1,true)
