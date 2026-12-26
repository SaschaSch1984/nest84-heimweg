extends RefCounted
## Dress the existing hero, once per visual change. All material overrides live on this
## one rig. Costs, identifiers, item ownership and damage belong to their own services.
const Forge=preload("res://forge810/forge.gd")
const View=preload("res://forge810/appearance.gd")
const Mount=preload("res://forge810/visual_mount.gd")
const Motion=preload("res://motion810.gd")
var g
var mount=Mount.new()
var progress:=0.
var _body:Node3D
var _key:=""
var _hold:=0.
var _pending:=false
var _level:=1
var _equipped:=false
var _lod:=-1
var _weather_clock:=0.
var _icons:={}

func clear():
	mount.unbind()
	_key=""
	_level=1
	_hold=0.
	progress=0.
	_equipped=false
	_pending=false
	_body=null
	_weather_clock=0.
	_lod=-1
	_icons.clear()
	View.reset_cache()

func _add(mapping:Dictionary,row:Dictionary):
	var key:String=row.get("key","").trim_prefix("user/")
	if key.is_empty() or key in mapping or row.get("archived",false) or row.get("conflict",false):return
	var id:String=g.smith.forge.instance_for(key)
	if id=="":return
	var visual:Dictionary=g.smith.forge.visual_state(id)
	if not visual.is_empty():mapping[key]=visual

# Called after identity and armoury have both applied their normal overrides.
func prepare(config:Dictionary)->Dictionary:
	if g==null or g.smith==null or g.smith.forge==null:return config
	var mapping:={}
	for row in config.get("arsenal",{}).values():_add(mapping,row)
	for finger in config.get("ring_models",[]):
		for ring in finger:_add(mapping,ring)
	return View.outfit(config,mapping) if not mapping.is_empty() else config

func _environment()->Dictionary:
	var state:Dictionary=g.polish.surface_state()
	var indoor:bool=state.indoors or not g.room.is_empty()
	var distance:float=g.cam.position.distance_to(g.hero.position)
	var simple:bool=not g.polish.active and not indoor
	var detail:int=int(state.detail)
	var next:=0
	if detail==0 or distance>(15. if _lod==2 else 17.):next=2
	elif simple or detail==1 or distance>(8. if _lod==1 else 9.):next=1
	_lod=next
	return g.smith.forge.apply_environment({"indoor":indoor,"lod":next,"snow":state.snow,"wetness":state.wetness,"mud":state.mud})

func dress():
	if g==null or not is_instance_valid(g.hero) or g.smith==null or g.smith.forge==null:return
	var hero=g.hero
	var outfit:Dictionary=hero.outfit_data
	# A greeting, a ride or a mirror can temporarily replace the model. Never
	# steal the attached weapon from a preview rig or reveal a hidden slot.
	var use_layers:=false
	if not outfit.get("greeting",false):
		for row in outfit.get("arsenal",{}).values():
			if row.has("forge810"):use_layers=true
		for finger in outfit.get("ring_models",[]):
			for row in finger:
				if row.has("forge810"):use_layers=true
	_body=hero.body
	_equipped=use_layers
	_pending=false
	var key:=""
	if _equipped and hero.rig.has("forge_hook"):key=g.smith.key_for(g.s.worn.get("weapon",-1))
	if key!=_key:
		_hold=0.
		progress=0.
		_key=key
	_level=g.smith.forge.context.get("owned",{}).get(key,{}).get("level",1)
	if not _equipped:
		mount.unbind()
		return
	mount.bind(hero,_environment())
	mount.set_draw(progress)
	_weather_clock=.15

func start_draw():
	if _key!="":_hold=3.4

# At projectile release, put the weapon in the hand even on a slow frame.
func launch():
	if _key=="" or not _equipped:return
	start_draw()
	progress=1.
	mount.set_draw(1.)

# Called after the hit code has advanced the central weapon bond. Only the
# visible milestone matters to this rig, so defer rebuilding it until rest.
func contact():
	if _key=="" or not _equipped:return
	progress=1.
	_hold=3.4
	mount.set_draw(1.)
	if g.academy.trial():return
	var id:int=g.s.worn.get("weapon",-1)
	if g.smith.key_for(id)!=_key:return
	var data:Dictionary=g.saga.forge.s.get(id,{})
	if data.is_empty():return
	var now:int=g.saga.forge.level(data)
	_pending=_pending or Forge.stage_for(now)!=Forge.stage_for(_level)
	_level=now

func tick(dt:float):
	if g==null or not is_instance_valid(g.hero):return
	if not is_instance_valid(_body) or g.hero.body!=_body:dress()
	if not _equipped:return
	var b=g.battle
	if _pending and b.swing<=0. and b.roll<=0.:g.inv.dress()
	_weather_clock-=dt
	if _weather_clock<=0.:
		mount.apply_environment(_environment())
		_weather_clock=.15
	if _key=="":return
	_hold=maxf(.0,_hold-dt)
	if b.swing>0.:
		_hold=3.4
		var kind:String=g.hero._kit("weapon").get("kind","")
		var peak:float=Motion.profile(kind)[1] if kind in Motion.RHYTHM else .3
		# Haste changes the time to impact. Use the existing animation clock.
		progress=maxf(progress,clampf((1.-b.swing/.30)/(.82*peak),0.,1.))
	elif b.roll<=0.:
		progress=move_toward(progress,1. if _hold>0. else 0.,dt/(.22 if _hold>0. else .58))
	g.hero.reach_for_weapon(progress)
	mount.set_draw(progress)

# Only live, customized items use the extra layer. Preview stages, old
# atlas entries and missing packs keep their original fallback.
func icon(id:int,state:int):
	var key:String=g.smith.key_for(id)
	var ledger=g.s.get("forge810")
	if not ledger is Dictionary or not ledger.get("instances") is Dictionary:return null
	if key not in ledger.instances or not ledger.has("rev"):return null
	var service=g.smith.forge
	var facts:Dictionary=service.context.get("owned",{}).get(key,{})
	if not facts.get("unlocked",false):return null
	var cache_key=[key,state,ledger.rev,service.context.revision]
	if cache_key in _icons:return _icons[cache_key]
	var v:Dictionary=service.visual_state(service.instance_for(key))
	if v.is_empty():return null
	v.wear=state
	var texture:=ImageTexture.create_from_image(View.icon(v))
	if _icons.size()>=32:_icons.erase(_icons.keys()[0])
	_icons[cache_key]=texture
	return texture
