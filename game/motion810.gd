extends RefCounted
## Durations in seconds, contact phase (0...1), family of gestures.
## The combat clock and the actor share the same curves, even with haste.
const CUT=0
const POINT=1
const OVERHEAD=2
const HOOK=3
const RHYTHM={
	"sword":[.345,.445,CUT], "greatsword":[.52,.535,CUT],
	"saber":[.32,.415,CUT], "twin":[.285,.38,CUT],
	"dagger":[.22,.33,POINT], "rapier":[.29,.40,POINT],
	"spear":[.415,.45,POINT], "hammer":[.60,.56,OVERHEAD],
	"axe":[.37,.495,OVERHEAD], "greataxe":[.555,.555,OVERHEAD],
	"mace":[.415,.50,OVERHEAD], "scythe":[.55,.50,HOOK],
	"halberd":[.48,.46,HOOK]
}

static func profile(kind:String)->Array:
	return RHYTHM.get(kind,RHYTHM.sword)

static func hand_weapon(actor)->String:
	var kit:Dictionary=actor.outfit_data.get("arsenal",{}).get("weapon",{})
	if not kit.is_empty() and kit.get("wear",0)<3:return kit.kind
	if actor.rig.has("lance"):return "spear"
	if actor.costume[4]==1:return "axe"
	return "sword"

static func apply_strike(actor,t:float):
	var rig:Dictionary=actor.rig
	var kind:=hand_weapon(actor)
	var cfg:=profile(kind)
	var peak:float=cfg[1]
	var mode:int=cfg[2]
	var heavy:=kind in ["hammer","greataxe","greatsword","scythe"]
	var settle:=1.-smoothstep(peak+.18,1.,t)
	var loaded:=smoothstep(0.,peak*.61,t)
	var strike:=smoothstep(peak*.60,peak,t)
	var finish:=smoothstep(peak,peak+.19,t)
	var anticipation:=loaded*(1.-strike)
	var weight:=loaded*settle
	var drive:=strike*(1.-smoothstep(peak+.075,.95,t))
	var counter:=.16 if heavy else .09
	var twist:=(-.73*anticipation+.175*strike+.64*finish)*settle
	var dip:=.038*anticipation+drive*.036
	var arm:=Vector3(1.37-.29*finish,-.91*(1.-strike)+.32*strike+.94*finish,.25)
	var thrust:=.17
	match mode:
		POINT:
			# Compact arm on the draw, then drive the point past the lead foot.
			twist=-.38*anticipation+.27*drive
			arm=Vector3(-.25+1.26*strike,.19+.04*strike,.16)
			if not rig.has("lance"):arm.x-=.33*finish
			thrust=.32 if kind=="spear" else .25
			dip=.035*anticipation+.046*drive
		OVERHEAD:
			twist=(-.465*anticipation+.26*strike+.19*finish)*settle
			arm=Vector3(2.16-1.11*strike-.55*finish,-.45+.71*strike+.22*finish,.28)
			dip=.018*anticipation+drive*(.097 if heavy else .054)
		HOOK:
			arm=Vector3(.99-.29*finish,-1.07+1.39*strike+.99*finish,.17)
			twist*=1.24
			thrust=.13
		CUT:
			if kind=="twin":
				var reply:=smoothstep(peak+.04,peak+.34,t)
				arm.y-=1.38*reply
				twist-=.48*reply*settle
			if heavy:arm.x+=.43*anticipation
	var trunk:Node3D=rig.trunk
	trunk.rotation.y=lerpf(trunk.rotation.y,0.,weight)+twist
	trunk.rotation.x+=counter*anticipation-(.21 if heavy else .11)*drive
	trunk.rotation.z-=.105*anticipation+.063*drive
	rig.head.rotation.y=lerpf(rig.head.rotation.y,0.,weight)-twist*.79
	rig.head.rotation.x+=drive*.103
	rig.rarm.rotation=rig.rarm.rotation.lerp(arm,weight)
	if rig.has("lance"):
		rig.lance.rotation.x=-weight*(.92+.83*strike)
	if actor.outfit_data.get("offhand",0)==0:
		# Off hand counterbalances the lunge and rises on the wind-up.
		rig.larm.rotation.x+=.72*anticipation-.57*drive
		rig.larm.rotation.z-=.28*weight
	else:
		rig.larm.rotation.x+=.46*anticipation
	if not actor.mounted:
		actor.body.position.z=.084*anticipation-thrust*drive
		actor.body.position.x+=.047*anticipation-.044*drive
		actor.body.position.y-=dip
		var plant:float=1.-actor.pace
		rig.lleg.rotation.x+=plant*(drive*.51+weight*.11)
		rig.lshin.rotation.x-=.61*plant*drive
		rig.rleg.rotation.x-=.27*plant*drive
		rig.rshin.rotation.x-=.34*plant*drive

static func tumble(actor,t:float,dir:Vector2):
	var rig:Dictionary=actor.rig
	var curl:=smoothstep(0.,.26,t)*(1.-smoothstep(.72,1.,t))
	var spin:=TAU*smoothstep(.04,.96,t)
	var pivot:Vector3=Vector3.UP*.74*actor.body.scale.y
	# Roll about the waist. The visual pivot never moves the collision body.
	var axis:=Vector3(dir.y,0.,-dir.x).normalized()
	var turn:=Basis(axis,spin)
	actor.body.basis=turn*Basis.from_scale(actor.body.scale)
	actor.body.position=pivot-turn*pivot+Vector3.UP*(.023*curl)
	rig.trunk.rotation=rig.trunk.rotation.lerp(Vector3(-.98,.14,.08),curl)
	rig.head.rotation.x-=.53*curl
	for key in ["l","r"]:
		var side:=1.0 if key=="r" else -1.0
		var leg:Node3D=rig[key+"leg"]
		var shin:Node3D=rig[key+"shin"]
		var arm:Node3D=rig[key+"arm"]
		leg.rotation.x=lerpf(leg.rotation.x,1.66+.23*side,curl)
		shin.rotation.x=lerpf(shin.rotation.x,-1.89,curl)
		arm.rotation=arm.rotation.lerp(Vector3(1.46,side*.55,side*.16),curl)
	if rig.has("cape"):rig.cape.rotation.x-=.82*curl
