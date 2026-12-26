extends Control
# Nur die Testszene zeigt diese beiden lokalen Motive.
var parts = {}
const INK = Color("5b3924")
func stroke(points):
	draw_polyline(PackedVector2Array(points),INK,2,true)

func _draw():
	if parts.has("a07_baum"):
		draw_colored_polygon(PackedVector2Array([Vector2(0,0),Vector2(140,0),Vector2(126,46),Vector2(143,84),Vector2(133,150),Vector2(0,150)]),Color("ebd39b"))
		stroke([Vector2(34,116),Vector2(58,103),Vector2(60,77),Vector2(43,60),Vector2(69,70),Vector2(86,49),Vector2(72,81),Vector2(73,105),Vector2(92,115)])
		stroke([Vector2(50,65),Vector2(21,59),Vector2(27,39),Vector2(45,34),Vector2(55,16),Vector2(82,20),Vector2(94,32),Vector2(110,36),Vector2(114,56),Vector2(86,64)])
		stroke([Vector2(16,123),Vector2(78,116),Vector2(133,119)])
	if parts.has("a07_wall"):
		draw_colored_polygon(PackedVector2Array([Vector2(140,0),Vector2(270,0),Vector2(270,150),Vector2(133,150),Vector2(143,84),Vector2(126,46)]),Color("efdaa8"))
		stroke([Vector2(133,119),Vector2(172,103),Vector2(225,104),Vector2(256,116)])
		stroke([Vector2(154,108),Vector2(154,71),Vector2(175,63),Vector2(175,49),Vector2(187,49),Vector2(187,57),Vector2(200,59),Vector2(212,76),Vector2(230,70),Vector2(245,80),Vector2(245,110)])
		for i in 3:
			draw_arc(Vector2(201,86+i*8),45,0,PI,32,INK,1.7,true)
		for i in 6:
			draw_line(Vector2(164+i*15,83),Vector2(164+i*15,91),INK,1.7)
