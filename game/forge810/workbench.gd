extends Control
## Modales Fenster für einen ausgewählten vollständigen Arsenal-Schlüssel.
## 01 empfängt nur einen Vorschlag. Das Fenster ändert weder Besitz noch Bestände.
signal submitted(plan: Dictionary)
signal closed

const Art = preload("res://forge810/appearance.gd")
const Emblem = preload("res://forge810/ui_emblem.gd")
const BODY = preload("res://Inter_400Regular.ttf")
const BOLD = preload("res://Inter_700Bold.ttf")
const SERIF = preload("res://Lora_700Bold.ttf")
const NIGHT := Color("091722")
const PANEL := Color("122735")
const EDGE := Color("314c5b")
const CELL := Color("183444")
const GOLD := Color("f4c778")
const IVORY := Color("fff3dc")
const SUB := Color("b5cdd6")
const TEAL := Color("85e1cb")
const RED := Color("ff9c89")
const PAGE := 8
const STAT := {"attack":"Angriff", "guard":"Schutz (%)", "life":"Leben", "mana":"Mana",
	"magic":"Magie (%)", "speed":"Tempo (%)", "space":"Plätze"}
const TITLES := ["Bauteile", "Optik", "Einschmelzen"]
const SIZE := Vector2(1280,720)
enum Mode { PARTS, SKIN, SALVAGE }

var _forge
var _key := ""
var _instance := ""
var _base: Dictionary
var _draft: Dictionary
var _installed: Dictionary
var _quote: Dictionary
var _parts: Array
var _skins: Array
var _part := 0
var _page := 0
var _mode := Mode.PARTS
var _stock_only := false
var _pending := false
var _arm_salvage := false
var _warning := ""
var _canvas: Control
var _card: Control
var _left: Control
var _middle: Control
var _list: Control
var _summary: Control
var _bottom: Control
var _modal: Control
var _balance: Label
var _edit_name: LineEdit
var _edit_mark: LineEdit
var _search: LineEdit
var _tooltip: Label
var _texture: TextureRect
var _last_visual: Dictionary

# Standalone workbench previews have no HUD and keep the original captions.
func _ui814(value) -> String:
	var hud=get_parent()
	return hud.local814(value) if hud and hud.has_method("local814") else str(value)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 110
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(_resize)
	hide()

func setup(forge, key: String) -> void:
	if _pending: return
	_forge = forge
	_key = key
	_base = forge.describe(key)
	_instance = forge.instance_for(key)
	_parts = forge.parts_for(key)
	_skins = forge.appearances(key)
	_draft = forge.current_request(key).duplicate(true)
	_draft.merge({"key":key,"name":"","mark":"","parts":{},"skin":""})
	_draft.buy_tier2 = false
	_installed = _draft.parts.duplicate() if _instance!="" else {}
	for part in _parts:
		if part.get("fixed","") != "": _draft.parts[part.id] = part.fixed
	_part = 0
	_page = 0
	_mode = Mode.PARTS
	_stock_only = false
	_arm_salvage = false
	_warning = ""
	_last_visual = {}
	_clear(self)
	show()
	var dim := ColorRect.new()
	dim.color = Color("020912ed")
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	_canvas = _box(self, 0,0,1280,720, NIGHT,NIGHT,0)
	_resize()
	_header()
	if _base.is_empty() or _base.get("archived",false):
		_label(_canvas,40,300,1200,60,"Dieses Muster ist zurzeit nicht verfügbar.",28,IVORY,SERIF,1)
		return
	_card = _box(_canvas,32,100,340,520,PANEL,EDGE)
	_texture = TextureRect.new()
	_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add(_card,Emblem.new(),12,74,316,206)
	_add(_card,_texture,73,80,194,194)
	_left = _area(_card,0,0,340,520)
	_middle = _box(_canvas,384,100,456,520,PANEL,EDGE)
	var right := _box(_canvas,852,100,396,520,PANEL,EDGE)
	_label(right,18,14,205,20,"ARBEITSAUFTRAG",13,GOLD,BOLD)
	_label(right,18,42,208,20,"Eigener Name",14,SUB,BOLD)
	_label(right,244,42,138,20,"Schmiedezeichen",14,SUB,BOLD)
	_edit_name = _edit(right,"PieceName",18,67,216,40,_draft.name,"Name des Stücks",32)
	_edit_mark = _edit(right,"MakersMark",244,67,134,40,_draft.mark,"Kürzel",12)
	_edit_name.text_changed.connect(_name_changed)
	_edit_mark.text_changed.connect(_name_changed)
	_summary = _area(right,0,116,396,404)
	_bottom = _area(_canvas,32,631,1216,68)
	_mode_panel()
	_refresh(true)

func _resize() -> void:
	if not is_instance_valid(_canvas): return
	var ratio := minf(size.x/SIZE.x, size.y/SIZE.y)
	_canvas.scale = Vector2.ONE * ratio
	_canvas.position = ((size-SIZE*ratio)*0.5).round()

func _input(event) -> void:
	if not is_visible_in_tree() or not (event is InputEventKey and event.pressed and not event.echo): return
	if event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if _pending: return
		if is_instance_valid(_search) and _search.is_inside_tree() and _search.has_focus() and _search.text != "":
			_search.clear()
			_filter("")
		elif _mode != Mode.PARTS:
			_set_mode(Mode.PARTS)
		else:
			_close()

func _close() -> void:
	if _pending or not visible: return
	hide()
	closed.emit()

func _clear(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()

func _add(parent, c, x, y, w, h):
	parent.add_child(c)
	c.position = Vector2(x,y)
	c.size = Vector2(w,h)
	return c

func _style(bg:Color, border:Color, r:int=7) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(r)
	return style

func _area(parent,x,y,w,h) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return _add(parent,c,x,y,w,h)

func _box(parent,x,y,w,h,bg,border,r:=10) -> Panel:
	var c := Panel.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_theme_stylebox_override("panel",_style(bg,border,r))
	return _add(parent,c,x,y,w,h)

func _rule(parent,x,y,w,color:=EDGE) -> void:
	var c := ColorRect.new()
	c.color = color
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add(parent,c,x,y,w,1)

func _label(parent,x,y,w,h,caption,px:=15,color:=IVORY,font:=BODY,align:=0) -> Label:
	var c := Label.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_theme_font_override("font",font)
	c.add_theme_font_size_override("font_size",px)
	c.add_theme_color_override("font_color",color)
	c.horizontal_alignment = align
	c.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	c.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	c.clip_text = true
	c.text = _ui814(caption)
	return _add(parent,c,x,y,w,h)

func _button(parent,id,x,y,w,h,caption,fn:Callable,active:=false,tone:=GOLD,px:=15) -> Button:
	var c := Button.new()
	c.name = id
	c.text = _ui814(caption)
	c.alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_theme_font_override("font",BOLD)
	c.add_theme_font_size_override("font_size",px)
	c.add_theme_stylebox_override("normal",_style(CELL.lerp(tone,.08) if active else CELL,tone if active else EDGE))
	c.add_theme_stylebox_override("hover",_style(CELL.lightened(.08),tone))
	c.add_theme_stylebox_override("pressed",_style(NIGHT,tone))
	c.add_theme_stylebox_override("focus",_style(Color.TRANSPARENT,TEAL))
	c.add_theme_stylebox_override("disabled",_style(NIGHT,EDGE))
	c.add_theme_color_override("font_color",tone if active else IVORY)
	c.add_theme_color_override("font_hover_color",tone)
	c.add_theme_color_override("font_disabled_color",Color("82929e"))
	c.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	c.pressed.connect(fn)
	return _add(parent,c,x,y,w,h)

func _edit(parent,id,x,y,w,h,value,placeholder,limit) -> LineEdit:
	var c := LineEdit.new()
	c.name = id
	c.add_theme_font_override("font",BODY)
	c.add_theme_font_size_override("font_size",15)
	c.add_theme_constant_override("minimum_character_width",1)
	c.add_theme_color_override("font_color",IVORY)
	c.add_theme_color_override("font_placeholder_color",Color("9fb6bf"))
	for state in ["normal","read_only","focus"]:
		var st := _style(Color.TRANSPARENT if state=="focus" else NIGHT,TEAL if state=="focus" else EDGE)
		st.content_margin_left=10
		st.content_margin_right=10
		c.add_theme_stylebox_override(state,st)
	c.max_length = limit
	c.text = str(value)
	c.placeholder_text = _ui814(placeholder)
	c.tooltip_text = _ui814(placeholder+" · bis zu %d Zeichen"%limit)
	return _add(parent,c,x,y,w,h)

func _header() -> void:
	_label(_canvas,34,11,490,20,"H E I M W E G      /      W A F F E N K A M M E R",12,GOLD,BOLD)
	_label(_canvas,31,32,585,49,"Die Seele der Schmiede",36,IVORY,SERIF)
	_balance = _label(_canvas,611,30,462,39,_funds(),18,GOLD,BOLD,2)
	_button(_canvas,"Close",1096,27,152,45,"Schließen   ×",_close)
	_rule(_canvas,32,88,1216,Color("705937"))

func _funds() -> String:
	return "%d Kupfer     ·     %d Erz"%[int(_forge.context.get("coins",0)),int(_forge.context.get("ore",0))]

func _name_changed(_s: String) -> void:
	if _pending: return
	_draft.name = _edit_name.text
	_draft.mark = _edit_mark.text
	_refresh(true)

func _set_mode(new_mode: int) -> void:
	if _pending or _mode == new_mode: return
	_mode = new_mode
	_page = 0
	_stock_only = false
	_edit_mark.editable = _mode!=Mode.SALVAGE
	_edit_name.editable = _mode!=Mode.SALVAGE
	var details: Dictionary = _forge.current_request(_key) if _mode==Mode.SALVAGE else _draft
	_edit_name.text = details.get("name","")
	_edit_mark.text = details.get("mark","")
	if _mode!=Mode.SALVAGE: _mode_panel()
	_refresh(true)

func _mode_panel() -> void:
	_clear(_middle)
	_search = null
	for j in 3:
		var b := _button(_middle,"Mode"+str(j),14+144*j,14,140,38,TITLES[j],_set_mode.bind(j),_mode==j,RED if j==2 else GOLD)
		if j==Mode.SALVAGE and _instance=="":
			b.disabled = true
			b.tooltip_text = _ui814("Nur eigene Einzelstücke mit nachgewiesenem Verbrauch.")
	_rule(_middle,14,64,428)
	if _mode==Mode.SALVAGE: return
	if _mode==Mode.PARTS:
		var back := _button(_middle,"PreviousPart",14,76,45,43,"‹",_cycle_part.bind(-1),false,GOLD,22)
		var next := _button(_middle,"NextPart",397,76,45,43,"›",_cycle_part.bind(1),false,GOLD,22)
		back.disabled = _parts.size()<2
		next.disabled = back.disabled
		var title := "Keine passenden Bauteile"
		if not _parts.is_empty(): title = "%s     ·     %d / %d"%[_parts[_part].name,_part+1,_parts.size()]
		_label(_middle,66,76,324,43,title,21,IVORY,SERIF,1)
	else:
		_label(_middle,14,71,428,24,"Aussehen übernehmen",18,IVORY,SERIF,1)
		_label(_middle,14,97,428,21,"Werte, Set und Besitz bleiben unverändert.",14,SUB,BODY,1)
	_search = _edit(_middle,"Filter",14,131,288,40,"","Werkstoff suchen" if _mode==Mode.PARTS else "Aussehen suchen",55)
	_search.clear_button_enabled = true
	_search.text_changed.connect(_filter)
	if _mode==Mode.PARTS:
		var only := _button(_middle,"InStock",311,131,131,40,"Nur Vorrat",_toggle_stock,_stock_only,TEAL)
		only.tooltip_text = _ui814("Zeige Werkstoffe, für die der Vorrat ausreicht.")
	else:
		_button(_middle,"ResetSkin",311,131,131,40,"Original",_choose.bind(""))
	_list = _area(_middle,14,182,428,328)
	_options()

func _cycle_part(direction: int) -> void:
	if _parts.is_empty(): return
	_select_part(posmod(_part+direction,_parts.size()))

func _select_part(n: int) -> void:
	if _pending: return
	_mode = Mode.PARTS
	_edit_name.editable = true
	_edit_mark.editable = true
	_part = n
	_page = 0
	_stock_only = false
	_mode_panel()
	_refresh(false)

func _toggle_stock() -> void:
	_stock_only = not _stock_only
	var previous := _search.text
	_page = 0
	_mode_panel()
	_search.text = previous
	_options()

func _filter(_s: String) -> void:
	_page = 0
	_options()

func _turn(direction: int) -> void:
	_page += direction
	_options()

func _choose(key: String) -> void:
	if _pending: return
	if _mode==Mode.PARTS:
		if _parts.is_empty() or _parts[_part].get("fixed","")!="": return
		var slot = _parts[_part].id
		if key=="": _draft.parts.erase(slot)
		else: _draft.parts[slot] = key
	elif _mode==Mode.SKIN: _draft.skin = key
	else: return
	_options()
	_refresh(true)

func _hint(value: String) -> void:
	if is_instance_valid(_tooltip):
		_tooltip.text = _ui814(value)

func _options() -> void:
	_clear(_list)
	var all: Array = []
	var locked := false
	var selected := ""
	var query := _search.text.strip_edges().to_lower()
	if _mode==Mode.SKIN:
		selected = _draft.skin
		all.append({"key":"","title":"Original"})
		all.append_array(_skins)
	elif not _parts.is_empty():
		var part = _parts[_part]
		locked = part.get("fixed","")!=""
		selected = _draft.parts.get(part.id,"")
		if not locked: all.append({"key":"","name":"Grundfassung"})
		# Reserve the needs of other modified slots sharing the same material.
		var reserved := {}
		for other in _parts:
			var material: String = _draft.parts.get(other.id,"")
			if other.id==part.id or material=="" or _installed.get(other.id,"")==material: continue
			for r in other.options:
				if r.key==material:
					reserved[material] = reserved.get(material,0)+r.units
					break
		for option in part.options:
			if locked and option.key!=part.fixed: continue
			var row: Dictionary = option.duplicate()
			row.installed = _installed.get(part.id,"")==row.key
			row.stock = maxi(0,row.stock-reserved.get(row.key,0))
			if _stock_only and row.stock<row.units and not row.installed: continue
			all.append(row)
	var filtered := []
	for row in all:
		if query.is_empty() or query in str(row.get("title",row.get("name",""))).to_lower() or query in row.key:
			filtered.append(row)
	var pages := maxi(1,ceili(float(filtered.size())/PAGE))
	_page = clampi(_page,0,pages-1)
	if filtered.is_empty():
		_label(_list,0,90,428,28,"Keine Treffer",20,IVORY,SERIF,1)
		_button(_list,"Clear",112,135,204,44,"Filter zurücksetzen",_reset_filter)
	for i in range(_page*PAGE,mini(filtered.size(),(_page+1)*PAGE)):
		var data = filtered[i]
		var j := i%PAGE
		var active: bool = selected==data.key
		var tint := Color.from_string(data.get("tint",""),TEAL)
		var title: String = data.get("title",data.get("name",""))
		var detail: String = "Ohne Übertragung" if data.key=="" else "Eigene Vorlage"
		var hint := title
		var col := SUB
		if _mode==Mode.PARTS:
			detail = "Kein Zusatz"
			if data.key!="":
				var units = int(data.units)
				var stock = int(data.stock)
				var missing = maxi(0,units-stock)
				detail = "%d / %d da"%[stock,units]
				if data.installed:
					detail = "Bereits verbaut"
					col = TEAL
				elif stock>=units: col = TEAL
				elif int(data.tier)>=3:
					detail += " · Fund"
					col = RED
				else:
					detail += " · %d K"%[missing*int(data.price)]
					col = GOLD
				hint = "%s   ·   Stufe %d   ·   %s"%[title,data.tier,data.source]
		elif title.length()>21 and " · " in title:
			detail = title.get_slice(" · ",0)
			title = title.substr(detail.length()+3)
		var b := _button(_list,"Option"+str(j),216*(j%2),63*(j/2),212,57,"",_choose.bind(data.key),active,tint)
		b.set_meta("choice",data.key)
		b.tooltip_text = _ui814(hint)
		b.mouse_entered.connect(_hint.bind(hint))
		b.focus_entered.connect(_hint.bind(hint))
		if locked: b.disabled=true
		_box(b,9,10,5,37,tint,tint,2)
		_label(b,22,6,182,22,title,14,tint.lightened(.38) if active else IVORY,BOLD)
		_label(b,22,29,181,20,detail,13,col)
	var prev := _button(_list,"PreviousPage",0,255,48,36,"‹",_turn.bind(-1),false,GOLD,22)
	var next := _button(_list,"NextPage",380,255,48,36,"›",_turn.bind(1),false,GOLD,22)
	prev.disabled=_page==0
	next.disabled=_page+1>=pages
	_label(_list,57,255,314,36,"%d Treffer    ·    Seite %d / %d"%[filtered.size(),_page+1,pages],14,SUB,BOLD,1)
	_tooltip=_label(_list,0,297,428,27,"Festgelegter Werkstoff der Ausführung" if locked else "Vorrat / Bedarf    ·    K = Kupfer    ·    Fund = kein Kauf" if _mode==Mode.PARTS else "Nur freigegebene Vorlagen aus deinem Besitz",13,SUB,BODY,1)

func _reset_filter() -> void:
	_stock_only = false
	_page = 0
	_mode_panel()

func _refresh(changed: bool) -> void:
	if changed:
		_draft.buy_tier2 = false
		_arm_salvage = false
		_warning = ""
	_balance.text = _ui814(_funds())
	_clear(_summary)
	_clear(_bottom)
	if _mode == Mode.SALVAGE:
		_quote = _forge.plan_salvage({"instance_id":_instance})
		var effects = _forge.equipment_effects(_instance)
		_preview(_forge.visual_state(_instance),effects.get("profile",{}),{}, "")
		_salvage()
	else:
		_quote = _forge.preview_recipe(_draft.duplicate(true))
		_preview(_quote.get("visual",{}),_quote.get("stats",{}),_quote.get("before",{}),_quote.get("quality_name",""))
		_invoice()
	_actions()

func _value(field: String, n) -> String:
	match field:
		"delay": return ("%.3f s"%float(n)).replace(".",",")
		"power": return str(roundi(float(n)*100))+" %"
		"hardness": return str(int(n))+" %"
		_: return str(int(n))

func _preview(visual: Dictionary, stats: Dictionary, previous: Dictionary, grade: String) -> void:
	_clear(_left)
	var v := visual.duplicate(true)
	if v.get("item",{}).is_empty(): v.item = _base
	var caption: String = v.get("name","").strip_edges()
	if caption.is_empty(): caption = _base.title
	v.erase("name")
	if _last_visual!=v:
		var picture: Image = Art.icon(v)
		_texture.texture = ImageTexture.create_from_image(picture) if picture!=null and not picture.is_empty() else null
		_last_visual=v
	var title_size := 21
	while title_size>14 and SERIF.get_string_size(_ui814(caption),HORIZONTAL_ALIGNMENT_LEFT,-1,title_size).x>309:
		title_size -= 1
	_label(_left,12,12,316,24,str(_base.get("house",""))+"   ·   "+_base.type,14,GOLD,BOLD,1)
	_label(_left,12,36,316,32,caption,title_size,IVORY,SERIF,1)
	_texture.tooltip_text=_ui814(caption)
	_texture.mouse_filter=Control.MOUSE_FILTER_STOP
	if _texture.texture==null:
		_label(_left,10,158,320,36,"Vorschau nicht verfügbar",14,SUB,BODY,1)
	var legend := "Qualität   ·   "+grade if grade!="" else "Eigenes Stück" if _instance!="" else "Vorschau"
	if v.get("mark","")!="": legend+="   /   "+str(v.mark)
	_label(_left,12,275,316,25,legend,14,TEAL,BOLD,1)
	_rule(_left,17,309,306)
	var diffs := not previous.is_empty() and _mode!=Mode.SALVAGE
	_label(_left,17,319,140,21,"Werte",14,SUB,BOLD)
	if diffs: _label(_left,143,319,85,21,"Bisher",14,SUB,BOLD,2)
	_label(_left,234,319,89,21,"Entwurf" if diffs else "Aktuell",14,GOLD,BOLD,2)
	var stat: String=stats.get("stat",_base.get("stat",""))
	var rows: Array=[["value",STAT.get(stat,stat)],["hardness","Haltbarkeit"]]
	if _base.slot=="weapon": rows.append_array([["delay","Pause"],["power","Schaden"]])
	rows.append(["sockets","Sockel"])
	for i in rows.size():
		var field: String = rows[i][0]
		var y := 349+31*i
		_label(_left,17,y,135,25,rows[i][1],15,SUB)
		var fresh = stats.get(field,_base.get(field,100 if field=="hardness" else 0))
		var movement = 0
		if diffs:
			var old = previous.get(field,fresh)
			_label(_left,145,y,83,25,_value(field,old),15,IVORY,BODY,2)
			if _value(field,fresh)!=_value(field,old):
				movement=(1 if fresh>old else -1)*(-1 if field=="delay" else 1)
		_label(_left,231,y,92,25,_value(field,fresh),15,TEAL if movement>0 else RED if movement<0 else IVORY,BOLD,2)
		if movement!=0:
			var higher: bool = (movement>0) != (field=="delay")
			_label(_left,234,y,14,25,"▲" if higher else "▼",11,TEAL if movement>0 else RED,BOLD,1)

func _invoice() -> void:
	var costs: Dictionary = _quote.get("costs",{})
	var buy: Dictionary = costs.get("buy",{})
	_label(_summary,18,0,295,23,"Bauteile",15,IVORY,BOLD)
	_label(_summary,264,0,114,23,"Bedarf",13,SUB,BOLD,2)
	var pitch := 30 if _parts.size()==6 else 36
	for i in _parts.size():
		var part = _parts[i]
		var key: String = _draft.parts.get(part.id,"")
		var mat: Dictionary = _forge.material(key) if key!="" else {}
		var fixed: bool = part.get("fixed","")!=""
		var picked: bool = _mode==Mode.PARTS and _part==i
		var b := _button(_summary,"Part"+str(i),17,28+i*pitch,362,28 if pitch==30 else 32,"",_select_part.bind(i),picked,TEAL)
		_label(b,10,3,111,25,part.name,14,TEAL if picked else SUB,BOLD)
		var title: String = mat.get("name","Grundfassung")
		var tint := Color.from_string(mat.get("tint",""),IVORY)
		_label(b,132,3,180,25,title,14,tint.lightened(.42) if not mat.is_empty() else SUB,BODY)
		var quantity := "–"
		var retained: bool = key!="" and _installed.get(part.id,"")==key
		if not retained:
			for row in part.options:
				if row.key==key:
					quantity = "%d ×"%row.units
					break
		_label(b,315,3,37,25,quantity,13,IVORY,BOLD,2)
		b.tooltip_text = _ui814(str(part.name)+" · "+title+(" · feste Ausführung" if fixed else "")+(" · bereits verbaut" if retained else ""))
	var skin: String = _draft.get("skin","")
	var skin_name := "Original"
	for row in _skins:
		if row.key==skin: skin_name = row.title
	if _parts.is_empty():
		_label(_summary,18,59,358,37,"Die Vorlage hat eine feste Ausführung.",15,SUB)
	var skin_button := _button(_summary,"Look",17,209,362,32,"",_set_mode.bind(Mode.SKIN),_mode==Mode.SKIN,TEAL)
	_label(skin_button,10,3,109,25,"Optik",14,TEAL if _mode==Mode.SKIN else SUB,BOLD)
	_label(skin_button,132,3,219,25,skin_name,14,IVORY)
	skin_button.tooltip_text=_ui814(skin_name)
	_rule(_summary,18,251,360)
	var caption := str(_quote.get("job","Handwerk"))+"  ·  Stufe "+str(_quote.get("required",0))
	_label(_summary,18,260,360,21,caption,14,SUB)
	var amount := "%d Kupfer   +   %d Erz"%[costs.get("coins",0),costs.get("ore",0)]
	_label(_summary,18,285,75,27,"Gesamt",16,IVORY,BOLD)
	_label(_summary,98,285,280,27,amount,18,GOLD,BOLD,2)
	var add_price := 0
	var lines := PackedStringArray()
	for key in buy:
		var mat: Dictionary = _forge.material(key)
		var price: int = int(buy[key])*int(mat.get("price",0))
		lines.append("%d × %s, %d Kupfer"%[buy[key],mat.get("name",key),price])
		add_price += price
	var subtext := "Kein Zukauf" if buy.is_empty() else "Davon %d Kupfer für %d Werkstoffarten"%[add_price,buy.size()]
	if buy.size()==1: subtext="Davon "+lines[0]
	var extras := _label(_summary,18,314,360,22,subtext,14,SUB)
	extras.mouse_filter = Control.MOUSE_FILTER_STOP
	extras.tooltip_text = _ui814("\n".join(lines))
	if _quote.get("confirm",false) or _draft.buy_tier2:
		var accepted: bool = _draft.buy_tier2
		var accept := _button(_summary,"BuyTier2",18,346,360,42,"",_toggle_purchase,accepted,TEAL)
		_box(accept,10,12,18,18,TEAL if accepted else NIGHT,TEAL,3)
		if accepted: _label(accept,10,8,18,26,"✓",14,NIGHT,BOLD,1)
		_label(accept,39,7,310,28,"Zukauf von Stufe 2 bestätigen",15,TEAL if accepted else IVORY,BOLD)
		accept.tooltip_text = _ui814("\n".join(lines))
	else:
		_label(_summary,18,345,360,42,"Stufe 3 und 4 nur aus eigenem Vorrat.",14,TEAL)

func _toggle_purchase() -> void:
	if _pending: return
	_draft.buy_tier2 = not _draft.buy_tier2
	_warning = ""
	_refresh(false)

func _salvage() -> void:
	_mode_panel()
	_label(_middle,17,82,422,34,"Rückgewinnung",23,IVORY,SERIF,1)
	_label(_middle,17,122,422,23,"Höchstens die Hälfte je Werkstoff, abgerundet.",14,SUB,BODY,1)
	var returns: Dictionary = _quote.get("returns",{})
	var i := 0
	for key in returns:
		if i>=6: break
		var mat: Dictionary=_forge.material(key)
		var y := 166+43*i
		_box(_middle,21,y,414,39,NIGHT,EDGE,6)
		_box(_middle,34,y+10,5,19,Color.from_string(mat.get("tint",""),TEAL),EDGE,2)
		_label(_middle,52,y+4,282,31,mat.get("name",key),16,IVORY,BOLD)
		_label(_middle,338,y+4,79,31,"+%d"%returns[key],16,TEAL,BOLD,2)
		i+=1
	if returns.is_empty():
		_label(_middle,17,213,422,27,"Keine Werkstoffe zur Rückgabe",16,SUB,BOLD,1)
	_label(_middle,17,444,422,24,"Gezählt wird der dokumentierte Verbrauch.",14,SUB,BODY,1)
	_label(_middle,17,471,422,24,"Die Vorschau verändert dein Gepäck nicht.",14,TEAL,BODY,1)
	_label(_summary,17,3,362,23,"Original im Besitz",15,GOLD,BOLD)
	_label(_summary,17,31,362,24,_base.title,16,IVORY,BOLD)
	_rule(_summary,17,77,362)
	var hints = ["Getragene, gebundene, geschützte,", "verliehene und unersetzliche Stücke", "sind gesperrt."]
	for j in hints.size():
		_label(_summary,17,98+24*j,362,24,hints[j],16,SUB)
	_label(_summary,17,220,362,28,"Das Original geht dabei verloren.",17,RED,BOLD)
	_label(_summary,17,253,362,22,"Offene Entwürfe werden nicht gefertigt.",14,SUB)
	_button(_summary,"Back",17,330,362,46,"Zurück zur Werkbank",_set_mode.bind(Mode.PARTS))

func _actions() -> void:
	var errors: Array = _quote.get("errors",[])
	var valid: bool = _quote.get("ok",false)
	var color := TEAL if valid else RED
	var title := "Entwurf bereit" if valid else "Auftrag noch nicht möglich"
	var status := "Beim Schmieden werden die angezeigten Kosten fällig."
	var caption := "Umschmieden" if _instance!="" else "Herstellen"
	if _mode==Mode.SALVAGE:
		caption = "Endgültig einschmelzen" if _arm_salvage else "Einschmelzen …"
		if valid:
			title = "Letzte Bestätigung" if _arm_salvage else "Einschmelzen möglich"
			status = "Das Stück wird unwiderruflich entfernt." if _arm_salvage else "Erst nach einer zweiten Bestätigung wird der Auftrag übergeben."
			color = RED if _arm_salvage else GOLD
	elif _instance!="": status = "Name, Bindung und Runen bleiben am selben Exemplar erhalten."
	if not errors.is_empty(): status="   ·   ".join(errors)
	if not _warning.is_empty():
		title="Auftrag prüfen"
		color=GOLD
		status=_warning
	var confirm := _mode==Mode.SALVAGE and _arm_salvage
	var width := 575 if confirm else 895
	_label(_bottom,0,5,width,23,title,16,color,BOLD)
	var line := _label(_bottom,0,31,width,29,status,15,SUB,BODY)
	line.mouse_filter = Control.MOUSE_FILTER_STOP
	line.tooltip_text = _ui814("\n".join(errors) if errors.size()>1 else status)
	var tone := RED if _mode==Mode.SALVAGE else GOLD
	# A second click at the original position cancels instead of destroying the item.
	if confirm: _button(_bottom,"Cancel",919,5,297,56,"Abbrechen",_set_mode.bind(Mode.PARTS))
	var send := _button(_bottom,"Submit",598 if confirm else 919,5,297,56,caption,_send,true,tone,17)
	send.disabled=not valid
	send.tooltip_text=_ui814(caption if valid else line.tooltip_text)
	if valid:
		send.add_theme_stylebox_override("normal",_style(tone,tone))
		send.add_theme_color_override("font_color",NIGHT)

func _send() -> void:
	if _pending or not visible or not _quote.get("ok",false): return
	var plan: Dictionary
	if _mode==Mode.SALVAGE:
		if not _arm_salvage:
			_arm_salvage = true
			_clear(_bottom)
			_actions()
			return
		plan = _forge.plan_salvage({"instance_id":_instance})
	else:
		plan = _forge.plan_craft(_draft.duplicate(true))
	# Compare the current invoice with the one the player just approved.
	for field in ["ok","token","request","action","key","instance_id","costs","returns","quality","stats"]:
		if plan.get(field,null)!=_quote.get(field,null):
			_reload_context()
			_warning = "Die Vorschau hat sich geändert. Prüfe bitte den Auftrag erneut."
			_clear(_bottom)
			_actions()
			return
	_pending = true
	_edit_name.release_focus()
	_edit_mark.release_focus()
	if is_instance_valid(_search): _search.release_focus()
	_modal = _box(_canvas,0,0,1280,720,Color("07141edc"),NIGHT,0)
	_modal.mouse_filter=Control.MOUSE_FILTER_STOP
	_label(_modal,40,325,1200,70,"Auftrag übergeben …",26,IVORY,SERIF,1)
	submitted.emit(plan.duplicate(true))

func show_result(ok: bool, message: String="") -> void:
	# 01 calls exactly once after central acceptance or rejection.
	if not _pending: return
	_pending = false
	_canvas.remove_child(_modal)
	_modal.queue_free()
	if ok:
		_close()
		return
	_reload_context()
	_warning = message if message!="" else "Die Schmiede hat den Auftrag abgelehnt."
	_clear(_bottom)
	_actions()

func _reload_context() -> void:
	_parts = _forge.parts_for(_key)
	_skins = _forge.appearances(_key)
	_installed = _forge.current_request(_key).get("parts",{}).duplicate() if _instance!="" else {}
	_part = clampi(_part,0,maxi(0,_parts.size()-1))
	if _mode!=Mode.SALVAGE: _mode_panel()
	_refresh(true)
