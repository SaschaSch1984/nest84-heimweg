extends RefCounted
## Original enamel pins. Generate a single antialiased mip chain per motif,
## shared by the map, the guide and the depth-tested world billboards.
const NAV=0
const MAIL=1
const DONE=2
const CRAFT=3
const TRADE=4
const PAW=5
const MAGIC=6
const FIND=7
const ALERT=8
const FEAST=9
const HOME=10
const ROSE=11
const HEART=12
const LEAF=13
const ALE=14
const ROAD=15
const HUES=["ffd072","75ceff","82efb6","ffa878","56e1d3","ff9bcf","c5a1ff","a4e982","ff756b","ff99db","eac691","ef6c93","ffc2af","97df95","ffd89b","b3cbe9"]
const TITLES=["Reiseziel","Gildenpost","Abgabebereit","Handwerk","Handel","Theos Fährte","Magie & Chronik","Fundstück","Straßensperre","Marktfest","Gebäude","Schwarze Rosen","Zuflucht","Natur & Kräuter","Taverne","Weg & Ausgang"]
const GLYPHS=[
	'<path d="M50 20 L57 40 77 48 57 56 50 77 43 56 23 48 43 40 Z"/><path d="M50 40 58 48 50 56 42 48Z" fill="#221b2c"/>',
	'<rect x="25" y="31" width="50" height="34" rx="4" fill="none" stroke-width="6"/><path d="M26 34 L50 51 74 34 M27 62 L42 47 M73 62 L58 47" fill="none" stroke-width="5"/>',
	'<path d="M24 49 L41 65 76 29" fill="none" stroke-width="10"/>',
	'<path d="M29 65 L51 43 58 50 36 73Z M36 32 Q45 22 55 31 L67 43 71 41 78 48 65 61 58 54 60 51 45 37 32 41Z"/>',
	'<path d="M29 40 H71 V68 H29 Z M39 43 V37 A11 11 0 0 1 61 37 V43" fill="none" stroke-width="6"/><path d="M50 47 L57 54 50 61 43 54Z"/>',
	'<ellipse cx="30" cy="42" rx="5" ry="7"/><ellipse cx="43" cy="31" rx="5" ry="8"/><ellipse cx="58" cy="31" rx="5" ry="8"/><ellipse cx="71" cy="42" rx="5" ry="7"/><path d="M50 44 C43 44 26 60 34 67 C40 73 44 66 50 66 C56 66 62 73 67 67 C75 60 58 44 50 44 Z"/>',
	'<path d="M50 22 70 46 50 73 30 46Z M50 22 V73 M30 46 H70" fill="none" stroke-width="5"/>',
	'<path d="M26 41 Q26 31 37 31 H63 Q74 31 74 41 V65 H26Z M25 46 H75 M36 32 V64 M64 32 V64" fill="none" stroke-width="5"/><rect x="46" y="44" width="8" height="10" rx="1"/>',
	'<path d="M50 21 L76 67 H24Z" fill="none" stroke-width="5"/><path d="M50 38 V50 M50 58 V59" stroke-width="6"/>',
	'<path d="M28 71 V26 Q39 21 51 27 Q63 33 73 27 V52 Q62 59 51 52 Q39 45 28 51" fill="none" stroke-width="5"/><path d="M49 32 56 40 49 47 42 39Z"/>',
	'<path d="M24 47 50 25 76 47 M32 41 V66 H44 V52 H56 V66 H68 V41" stroke-width="6" fill="none"/>',
	'<path d="M50 71 Q22 55 28 32 L46 40 57 27 72 33 Q76 54 50 71Z M30 34 L60 55 M70 33 L40 57" fill="none" stroke-width="5"/>',
	'<path d="M50 70 C26 54 20 42 29 32 Q40 23 50 37 Q60 23 71 32 C80 42 74 54 50 70Z"/>',
	'<path d="M29 68 L56 42 M37 60 Q22 34 70 24 Q73 66 40 60" fill="none" stroke-width="6"/>',
	'<path d="M29 30 H61 V67 H29Z M61 37 H73 V55 H61 M40 40 V57 M50 40 V57" fill="none" stroke-width="5"/>',
	'<path d="M50 23 V72 M26 31 H67 L75 39 67 47 H26Z" stroke-width="6" fill="none"/>'
]
var icons={}
var meshes={}
func color(i):
	return Color(HUES[i])
func icon(i):
	if icons.has(i):return icons[i]
	var tint=color(i)
	var svg='<svg xmlns="http://www.w3.org/2000/svg" width="160" height="180" viewBox="0 0 100 112">'
	svg+='<defs><linearGradient id="rim" x1="0" x2="0.35" y1="0" y2="1"><stop stop-color="#fff3cd"/><stop offset="0.37" stop-color="#c88a44"/><stop offset="0.62" stop-color="#704026"/><stop offset="1" stop-color="#ffe2a1"/></linearGradient><radialGradient id="core" cx="45%" cy="28%" r="74%"><stop stop-color="#'+tint.darkened(.62).to_html(false)+'"/><stop offset="1" stop-color="#0e101c"/></radialGradient></defs>'
	svg+='<path d="M50 4 C77 4 94 24 94 48 C94 70 79 80 66 89 L50 108 34 89 C21 80 6 70 6 48 C6 24 23 4 50 4Z" fill="url(#rim)" stroke="#120e18" stroke-width="5"/>'
	svg+='<circle cx="50" cy="48" r="39" fill="url(#core)" stroke="#211627" stroke-width="4"/><g stroke="#'+HUES[i]+'" fill="#'+HUES[i]+'" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'
	svg+='<circle cx="50" cy="48" r="36" fill="none" stroke-width="3"/><path d="M43 89 L50 98 57 89Z"/>'+GLYPHS[i]+'</g></svg>'
	var image=Image.new()
	if image.load_svg_from_string(svg)!=OK:return null
	image.generate_mipmaps()
	icons[i]=ImageTexture.create_from_image(image)
	return icons[i]
func mesh(i):
	if meshes.has(i):return meshes[i]
	var m=ShaderMaterial.new()
	m.shader=preload("res://zeichen815.gdshader")
	m.set_shader_parameter("seal",icon(i))
	var q=QuadMesh.new()
	q.size=Vector2(1.,1.125)
	q.material=m
	meshes[i]=q
	return q
func put(h,i,p,width):
	h.draw_texture_rect(icon(i),Rect2(p-Vector2(width*.5,width*.47),Vector2(width,width*1.125)),false)
