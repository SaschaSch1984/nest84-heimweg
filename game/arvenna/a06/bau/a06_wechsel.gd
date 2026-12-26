extends SceneTree
const BASE = "res://arvenna/a06/bau/"
var space: PhysicsDirectSpaceState3D
var count := 0
var errors := 0
func _initialize():
	call_deferred("test_cells")

func test_cells():
	var plan = JSON.parse_string(FileAccess.get_file_as_string("res://arvenna/a06/region.json"))
	var data = JSON.parse_string(FileAccess.get_file_as_string(BASE+"inhalt.json"))
	space = root.world_3d.direct_space_state
	for gate in plan.gates:
		var pad := Rect2(Vector2(gate.world_m[0]-184,gate.world_m[1]-184),Vector2(368,368))
		var normal := Vector3(gate.outward[0],0,gate.outward[1])
		var lateral := Vector3(absf(normal.z),0,absf(normal.x))
		var anchor := Vector3(gate.xz[0],gate.y,gate.xz[1])
		for roll in 2:
			var holder := Node3D.new()
			root.add_child(holder)
			for spec in data.cells:
				if pad.intersects(Rect2(Vector2(spec.grid[0],spec.grid[1])*256,Vector2(256,256))):
					holder.add_child(load(BASE+"cells/"+spec.file).instantiate())
			await physics_frame
			await physics_frame
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = BoxShape3D.new()
			q.shape.size = normal.abs()*24 + lateral*12 + Vector3.UP*4
			q.transform = Transform3D(Basis.IDENTITY,anchor-normal*12+Vector3.UP*2.08)
			if not space.intersect_shape(q,1).is_empty():errors+=1
			for depth in range(0,33):
				for offset in range(-6,7):
					var p = anchor-normal*depth+lateral*offset
					var hit = space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*2,p-Vector3.UP*2))
					if hit.is_empty() or absf(hit.position.y-gate.y)>.002 or hit.normal.y<.9999:
						errors+=1
						if errors<4:print("Error ",gate.id," ",depth," ",offset)
					count+=1
			print(gate.id," pass ",roll," cells ",holder.get_child_count()," errors ",errors)
			holder.free()
			await physics_frame
			var at = anchor-normal*12
			if not space.intersect_ray(PhysicsRayQueryParameters3D.create(at+Vector3.UP,at-Vector3.UP)).is_empty():
				errors+=1
	print("rays ",count," errors ",errors)
	quit(0 if errors==0 else 1)
