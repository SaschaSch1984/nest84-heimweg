extends RefCounted
## Social rolls happen AFTER the regional tickets have been drawn. They can
## add kin but never introduce another family, a mod, a boss or a dragon.
const Book=preload("res://bestiary/catalog.gd")
const Pack=preload("res://packs87.gd")

# Weight by requested size, left to right from one to six. Space and the
# 24-actor budget can leave fewer animals than the clan set out with.
const SIZE={
	"slime":[13,28,30,20,9],
	"goblin":[0,18,32,28,16,6],
	"orc":[0,42,38,20],
	"wolf":[6,27,34,22,11],
	"swarm":[0,20,29,25,17,9],
	"herd":[29,36,23,12],
	"guard":[20,43,26,11],
	"clan":[25,43,23,9],
	"lone":[100],
}
const SENTRIES=["goblin","orc","guard","wolf","clan"]
static func kind(key:String)->String:
	if Book.extras.has(key):return "guest"
	if key=="hw072":return "orc"
	if key=="hw069":return "goblin"
	if Book._built_in(key) and Book.rank(key)!="Normal":return "lone"
	match key:
		"slime","hw001","hw002","hw003","hw004":return "slime"
		"goblin","hw051","hw054":return "goblin"
		"hw059":return "orc"
		"wolf","hw041","hw034":return "wolf"
		"hw008","hw011","hw040","hw043":return "swarm"
		"hw026","hw027","hw029","hw030","hw032","hw038":return "herd"
		"skeleton","hw076","hw077","hw078","hw079":return "guard"
		"hw052","hw055","hw056","hw060","hw063":return "clan"
	return "lone"

static func size_at(key:String,ticket:int)->int:
	var weights=[18,64,18] if key in ["hw072","hw069"] else SIZE.get(kind(key),SIZE.lone)
	for i in weights.size():
		ticket-=weights[i]
		if ticket<0:return i+1
	return 1

# Admission in percent. Both parties must accept the newcomer. Orc
# companies do not take a weaker species into their camp. They can still
# encounter them on the road. Neutral crossings do not imply an alliance.
static func acceptance(left:String,right:String)->int:
	if Pack.family(left)=="dragon" or Pack.family(right)=="dragon":return 0
	if Book.matches(left) and Book.rank(left)=="Boss":return 0
	if Book.matches(right) and Book.rank(right)=="Boss":return 0
	if left in ["hw059","hw072"] or right in ["hw059","hw072"]:
		return 65 if left in ["hw059","hw072"] and right in ["hw059","hw072"] else 0
	var a=kind(left)
	var b=kind(right)
	if a==b and a!="lone" and a!="guest":return 60
	if "wolf" in [a,b]:return 4 if "goblin" in [a,b] else 0
	if "guard" in [a,b]:return 0
	if "goblin" in [a,b]:
		if "clan" in [a,b]:return 32
		return 14 if "slime" in [a,b] else 8
	if "herd" in [a,b] or "swarm" in [a,b]:return 20
	return 6
