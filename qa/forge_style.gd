extends SceneTree
# Isolated test of the actual town, equipment, combat and weather services.
# Example: XDG_DATA_HOME="$(mktemp -d)" godot --headless --path game --script "$PWD/qa/forge_style.gd"
# With an active display, omit --headless and set SHOTS to an existing directory.
const KEY="hw1_sword_0_0"
var g
var checks:=0
var failures:=0
func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)
	return ok
func shot(tag):
	var path=OS.get_environment("SHOTS")
	if DisplayServer.get_name()=="headless" or path.is_empty():return
	g.hud.photo=true
	g.msgtime=0.
	g.hud.queue_redraw()
	await RenderingServer.frame_post_draw
	ck(root.get_texture().get_image().save_png(path.path_join(tag+".png"))==OK,tag)
func pose(dt):
	g.hero.pose(dt,false,g.battle.swing/.30)
	g.forge_style.tick(dt)
func climate(rain,winter):
	g.worldbook.d.winter=winter
	g.s.weather=rain
	g.clockwork.apply()
	pose(.2)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/") or not DirAccess.get_files_at("user://").is_empty():
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	await g.begin(0)
	g.optsound=false
	g.show_screen("")
	g.s.coins=2500
	g.s.trade.fill(10)
	g.s.metal=99
	g.s.hw_stock={"steel":5,"dragonleather":5,"ruby":5,"gold":5,"rosewood":5}
	ck(g.smith.refresh().ok,"inventory")
	var req=g.smith.forge.current_request(KEY)
	req.parts={"blade":"steel","grip":"dragonleather","guard":"gold","pommel":"ruby","scabbard":"rosewood"}
	req.name="Sternenspur"
	req.mark="N84"
	var plan=g.smith.forge.plan_craft(req)
	if not ck(plan.ok,str(plan.get("errors",[]))):
		quit(1)
		return
	g.a=g.npcs[g.inv.work.OUTSIDE[0]].p
	var result=g.smith.transact(plan)
	if not ck(result.ok,str(result.get("errors",[]))):
		quit(1)
		return
	var id=g.inv.arsenal.lookup[KEY]
	g.inv.equip(id)
	g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	g.inv.arsenal.inscribe(id,1)
	g.s.saga.weapons[id]={"xp":53,"path":0,"visits":4,"bond":2,"dream":1}
	g.inv.dress()
	var actor=g.hero
	var style=g.forge_style
	if not ck(actor.rig.has("forge_hand") and actor.rig.has("forge_hook"),"weapon and holster"):
		quit(1)
		return
	var grip=actor.rig.forge_hand
	ck(g.s.worn.weapon==id and g.inv.have(id)==1,"one weapon")
	ck(actor._kit("weapon").forge810.mark=="N84","smith mark")
	ck(actor._kit("weapon").forge810.stage==0 and actor._kit("weapon").forge810.path==0,"initial bond")
	ck(actor._kit("weapon").rune_color!="","runes")
	ck(not actor._kit("weapon").forge810.sheath.is_empty(),"sheath")
	ck(not g.inv.arsenal.get_item(id).has("forge810"),"catalog intact")
	var tex=style.icon(id,0)
	ck(tex!=null and tex.get_width()==192 and tex==style.icon(id,0),"inventory image")
	g.inv.dress()
	ck(grip==actor.rig.forge_hand,"stable skeleton")
	g.worldbook.set_view(3)
	g.s.hour=16.95
	actor.rotation.y=1.98
	g.cam.position=actor.position+Vector3(.1,1.12,3.13)
	g.cam.look_at(actor.position+Vector3(.0,.94,0.))
	climate(0,0)
	ck(grip.global_position.distance_to(actor.rig.forge_hook.global_position)<.0001,"holster")
	var mat=grip.material_override
	var near_mesh=grip.mesh
	ck(mat.get_shader_parameter("weather")==Vector3.ZERO,"dry steel")
	await shot("holster")
	style.start_draw()
	pose(.26)
	ck(grip.get_parent().transform.is_equal_approx(Transform3D.IDENTITY),"hand alignment")
	actor.rotation.y=-1.
	pose(.18)
	await shot("steel")
	climate(1,0)
	ck(mat.get_shader_parameter("weather")==Vector3(1.,0.,1.),"wet steel")
	await shot("rain")
	climate(1,1)
	ck(mat.get_shader_parameter("weather").y==1. and mat.get_shader_parameter("weather").x==0.,"snow")
	await shot("snow")
	g.worldbook.set_view(1)
	pose(.2)
	ck(mat.get_shader_parameter("lod")==1 and grip.mesh==near_mesh,"mid")
	g.worldbook.set_view(0)
	pose(.2)
	ck(mat.get_shader_parameter("lod")==2 and grip.mesh.surface_get_array_len(0)<near_mesh.surface_get_array_len(0),"low")
	await shot("low")
	g.worldbook.set_view(3)
	pose(.2)
	ck(grip.mesh==near_mesh and mat.get_shader_parameter("lod")==0,"restore")
	var cam=g.cam.position
	g.cam.position+=Vector3(19,0,0)
	pose(.2)
	ck(mat.get_shader_parameter("lod")==2,"far")
	g.cam.position=cam
	pose(.2)
	ck(grip.mesh==near_mesh,"near")
	climate(0,0)
	pose(4.5)
	ck(style.progress==0.,"back to holster")
	g.s.hour=9.
	g.s.wild_seed=77021
	g.a=Vector2(-300,0)
	g.wild86.scout()
	var pack=g.units.filter(func(u):return u.has("pack86") and u.id=="hw001" and u.form=="hw001")
	if ck(not pack.is_empty(),"natural wild slime"):
		var u=pack.front()
		g.a=u.p+Vector2(-1.35,0)
		g.face=Vector2.RIGHT
		actor.position=g.v3(g.a)
		actor.rotation.y=-PI/2.
		g.cam.position=actor.position+Vector3(1.05,1.11,3.55)
		g.cam.look_at(actor.position+Vector3(.38,.94,0.))
		g.battle.attack()
		if ck(g.battle.jobs.size()>0,"swing queued"):
			var half=g.battle.jobs[0].wait*.5
			g.battle.tick(half)
			pose(half)
			ck(style.progress>0. and style.progress<1.,"drawing")
			ck(g.s.saga.weapons[id].xp==53,"no early XP")
			g.battle.tick(half+.002)
			pose(half+.002)
			ck(style.progress==1. and g.s.saga.weapons[id].xp==54,"contact earns one XP")
			ck(grip==actor.rig.forge_hand,"contact pose survives stage change")
			g.battle.tick(.5)
			pose(.5)
			ck(actor._kit("weapon").forge810.stage==1,"new bond")
	g.enter("d2")
	actor=g.hero
	climate(1,0)
	ck(g.room=="d2" and actor.rig.forge_hand.material_override.get_shader_parameter("weather")==Vector3.ZERO,"roof")
	g.s.tough[id]=0
	g.inv.dress()
	ck(actor._kit("weapon").wear==3 and actor._kit("weapon").rune_color=="","broken")
	g.inv.equip(0)
	ck(not actor.rig.has("forge_hook") and not actor.rig.has("forge_hand"),"old weapon")
	ck(g.inv.have(id)==1,"no copy")
	print("FORGE_STYLE ",checks," checks, failures=",failures)
	g.to_title()
	g.queue_free()
	await process_frame
	await process_frame
	quit(1 if failures>0 else 0)
