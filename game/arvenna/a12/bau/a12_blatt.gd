extends Control
# Reine Ansicht der lokalen Probe. Keine Kartenvergabe.
var copy := false
var title := ""
const INK := Color("273d40")
func _draw():
	draw_rect(Rect2(0,0,346,230),Color("ebd5a1"))
	draw_rect(Rect2(7,7,332,216),INK,false,2)
	draw_string(ThemeDB.fallback_font,Vector2(20,33),title,HORIZONTAL_ALIGNMENT_LEFT,-1,17,INK)
	draw_line(Vector2(20,42),Vector2(324,42),INK,1.5)
	var wall := PackedVector2Array([Vector2(21,66),Vector2(77,67),Vector2(274,67),Vector2(274,175)])
	draw_polyline(wall,INK,7,true)
	draw_polyline(PackedVector2Array([Vector2(74,67),Vector2(74,136),Vector2(61,170),Vector2(65,206)]),INK,3,true)
	draw_rect(Rect2(73,137,122,11),INK,false,2)
	for i in 11:
		draw_line(Vector2(80+i*10,137),Vector2(80+i*10,148),INK)
	for i in 5:
		for j in 3:
			var x:=110+i*31
			var y:=100+j*44
			if j==1 and i<4:continue
			draw_arc(Vector2(x,y),9,.45,2.7,10,Color("64827a"),1.4,true)
	for pos in [Vector2(274,179),Vector2(74,128)]:
		draw_rect(Rect2(pos-Vector2(13,4),Vector2(26,8)),INK)
		if pos.x<100 and not copy:continue
		draw_rect(Rect2(pos-Vector2(6,28),Vector2(12,26)),INK)
		draw_circle(pos-Vector2(0,23),3,Color("ffeca7"))
		for i in 5:
			var v:=Vector2.RIGHT.rotated(-PI*i/4)
			draw_line(pos-Vector2(0,24)+v*10,pos-Vector2(0,24)+v*16,INK,2)
