extends RefCounted
## Compact stride for the alternate jointed bodies used by the legion and pacts.
## No order changes. UI previews without a world blob keep their authored clock.
var _at:=Vector2.INF
var _cycle:=0.
var _length:=1.

func apply(a,delta:float,animal:bool):
	var here:=Vector2(a.position.x,a.position.z)
	var first:=not _at.is_finite()
	if first:
		_length=clampf((1.84 if animal else 1.36)*a.size,.69,3.8)
		_cycle=TAU*posmod(hash([a.oath,roundi(here.x*16.),roundi(here.y*16.)]),977)/977.
	var distance:=0. if first else here.distance_to(_at)
	_at=here
	var skip:=first or delta>.29 or distance>maxf(.58,delta*19.)
	if skip:
		a.pace=0.
	else:
		_cycle+=TAU*distance/_length
		a.pace=lerpf(a.pace,smoothstep(.0,.68,distance/maxf(.001,delta)),1.-exp(-delta*15.))
	a.step=_cycle
