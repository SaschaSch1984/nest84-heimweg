extends Node3D
var nela := Node3D.new()
var message := ""
var schedule
var speech
func _ready():
	var info = JSON.parse_string(FileAccess.get_file_as_string(get_script().resource_path.get_base_dir()+"/inhalt.json"))
	schedule = info.hooks[1].schedule
	speech = info.dialogues[0].text
	nela.name = "a05_nela"
	$a05_8_6.add_child(nela)
	for p in [[.48,1.15,.85,"196572"],[.36,.41,1.61,"c58d66"],[.66,.1,1.84,"edb947"],[.44,.2,1.94,"d5943f"]]:
		var part = MeshInstance3D.new()
		part.mesh = CylinderMesh.new()
		part.mesh.bottom_radius = p[0]*.5
		part.mesh.top_radius = p[0]*.43
		part.mesh.height = p[1]
		part.mesh.material = StandardMaterial3D.new()
		part.mesh.material.albedo_color = Color(p[3])
		part.position.y = p[2]
		nela.add_child(part)
	a05_hour(9)
	var marker = Marker3D.new()
	marker.name = "a05_feuertiegel"
	marker.position = Vector3(-1024,0,-220)
	add_child(marker)
func a05_hour(hour):
	var s = schedule[0 if hour>=6 and hour<18 else 1]
	nela.position = Vector3(s[1],0,s[2])
func a05_talk(at):
	if at.distance_to(nela.position)>3: return false
	message = speech
	return true
func a05_hint(at):
	if at.x > -1024:
		if at.distance_to(Vector3(5650,9,143))<4: return "Wegehaus · Die Gildenkarte bekommst du bei Mira am Kartentisch."
		return "A05 · Rohbau   |   Übergänge offen zur Prüfung durch 01   |   X %.1f   Z %.1f" % [at.x,at.z]
	if at.x > -1046: return "Feuertiegel · Bestand gesperrt    |    Nach Westen, dann nach Nordwesten zum Strand"
	if at.distance_to(nela.position)<3: return "Nela · E    "+message
	message = ""
	return "Stadtstrand · Nela am Netzstand, abends am Wasser" if at.z < -1350 else "Strandweg · den goldenen Pfählen folgen"
