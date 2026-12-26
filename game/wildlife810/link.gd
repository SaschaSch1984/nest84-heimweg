extends RefCounted
## Optional runtime glue for the central actor lifecycle. Never serialized.
const Look=preload("res://wildlife810/look.gd")
var _links:Dictionary={}

func _key(u:Dictionary)->int:
	var actor=u.get("ob")
	return actor.get_instance_id() if actor is Node3D and is_instance_valid(actor) else 0

func identity(u:Dictionary)->Dictionary:
	var k=_key(u)
	return _links[k].ids.duplicate() if _links.has(k) else {}

func bind(w,u:Dictionary,room:String="",returning_id:String="")->Dictionary:
	# Call only on a successful wild86.scout placement, after u.merge.
	var k=_key(u)
	if k==0 or room!="" or u.get("code","")!="" or not u.has("pack86") or not u.has("period") or u.get("hp",0)<=0:return {}
	if _links.has(k):return w.describe(_links[k].ids.entity_id)
	var e={"placed":true,"base":u.get("id"),"p":u.get("p"),"pack86":u.pack86,"period":u.period,"returning_id":returning_id}
	for field in ["form","forage","meals","biome","lured","test","protected","sandbox","simulation","preview","free_feed","source","test_feeding","free","free_feeding","test_feed","practice"]:
		if u.has(field):e[field]=u[field]
	var row=w.individualize(e)
	if row.is_empty():return {}
	for data in _links.values():
		if data.ids.entity_id==row.entity_id:return {}
	var view=Look.new()
	if not view.apply(u.ob,w.visual_state(row.entity_id)):
		w.detach(row.entity_id)
		return {}
	_links[k]={"ids":{"entity_id":row.entity_id,"encounter_id":row.encounter_id},"view":view}
	return row

func refresh(w,u:Dictionary)->bool:
	var k=_key(u)
	if not _links.has(k):return false
	var ref=_links[k]
	return ref.view.apply(u.ob,w.visual_state(ref.ids.entity_id))

func pose(u:Dictionary,delta:float):
	var k=_key(u)
	if _links.has(k):_links[k].view.animate(delta)

func before_form_change(u:Dictionary):
	# Remove the old view before 0.8.9 queues its old body for deletion.
	var k=_key(u)
	if _links.has(k):_links[k].view.detach()

func release(w,u:Dictionary):
	var k=_key(u)
	if not _links.has(k):return
	var ref=_links[k]
	ref.view.detach()
	w.detach(ref.ids.entity_id)
	_links.erase(k)

func clear(w):
	for entry in _links.values():entry.view.detach()
	_links.clear()
	w.clear_scene()
