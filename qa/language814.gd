extends SceneTree
# Uses a temporary desktop profile and a simulated external language folder.
const Language = preload("res://language814.gd")
var checks = 0
var failed = 0

func _initialize():
	call_deferred("_test")
func ck(value, message):
	checks += 1
	if not value:
		printerr("FAIL language814 ",message)
		failed += 1
func put(path, data):
	var f=FileAccess.open(path,FileAccess.WRITE)
	f.store_string(str(data))
	f.close()
func data(code,name,strings):
	return JSON.stringify({"format":"heimweg.lang/1","code":code,"name":name,"strings":strings})
func _test():
	var tmp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not tmp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(tmp+"/") or FileAccess.file_exists(Language.PREF) or DirAccess.dir_exists_absolute("user://Sprachen"):
		printerr("FAIL please use a fresh XDG_DATA_HOME under /tmp/heim-test.XXXXXXXX")
		quit(3)
		return
	var l = Language.new()
	l.setup()
	ck(l.code=="de" and l.label()=="Deutsch","German default")
	ck("en" in l.locales() and l.label("en")=="English","bundled English")
	ck(l.notes.is_empty(),str(l.notes))
	ck(l.line("Stufe 12")=="Stufe 12","German is untouched")
	ck(l.select("en"),"select")
	ck(l.line("Reise beginnen")=="Start journey","title")
	ck(l.line("Stufe 12")=="Level 12","number")
	ck(l.line("Stufe 12   ·   Rang F")=="Level 12   ·   Rank F","columns")
	ck(l.line("Wähle   einen   Ausgangspunkt")=="Choose a starting look","layout spaces")
	ck(l.line("Mensch")=="Human","create")
	ck(l.line("Unerforschte Gegend")=="Unerforschte Gegend","fallback")
	ck(l.line("123")=="123","digits")
	ck(not l.select("../x") and l.code=="en","unknown code")
	var copy=Language.new()
	copy.setup()
	ck(copy.code=="en","relaunch")
	var folder=ProjectSettings.globalize_path("user://Sprachen")
	ck(DirAccess.make_dir_absolute(folder)==OK,"folder")
	var es=folder.path_join("es.json")
	put(es,data("es","Español",{"Karte":"Mapa","Ziel {0} und {1}":"Destino {1} y {0}","Stufe {0}":"Nivel {0}","Zurück":"","Stufe {0} von {1}":"error {0}","{0}":"error","{1}":"error","Test":"abc\nDef"}))
	put(folder.path_join("es-extra.json"),data("es","Español",{"Hilfe":"Ayuda"}))
	put(folder.path_join("blank.json"),"{}")
	put(folder.path_join("broken.json"),"{broken")
	put(folder.path_join("x.json"),data("../../x","Outside",{"F":"foo"}))
	put(folder.path_join("de.json"),data("de","Deutsch",{"Karte":"Rewritten"}))
	put(folder.path_join("wrong.json"),data("xx","Mod",{"Karte":123,"anderes":null,"Versuch":"{2}"}))
	put(folder.path_join("ignore.gd"),"extends Node")
	var big=FileAccess.open(folder.path_join("huge.json"),FileAccess.WRITE)
	big.resize(Language.FILE_LIMIT+1)
	big.close()
	l.setup()
	ck(l.select("es"),"drop-in")
	ck(not l.locales().has("xx") and not l.locales().has("../../x"),"skip invalid")
	ck(l.notes.size()>=5,"bad data warnings")
	ck(l.line("Karte")=="Mapa" and l.line("Hilfe")=="Ayuda","merge")
	ck(l.line("Ziel Mira und Falk")=="Destino Falk y Mira","reorder")
	ck(l.line("Ziel {1} und Falk")=="Destino Falk y {1}","no recursive substitution")
	ck(l.line("Stufe 11")=="Nivel 11","clear cache")
	ck(l.line("Zurück")=="Zurück" and l.line("Test")=="Test","bad entry")
	for i in Language.CACHE_SIZE+80:l.line("Ziel "+str(i))
	ck(l._cache.size()<=Language.CACHE_SIZE,"bound")
	ck(l.select("de",false) and l.line("Karte")=="Karte","built-in unchanged")
	l.setup([])
	ck(l.code=="de" and l.locales()==["de"],"missing pack")
	ck(l.cycle() and l.code=="de","cycle one")
	put(Language.PREF,"../../unknown")
	l.setup()
	ck(l.code=="de","bad preferences")
	var main=load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	ck(main.lang814.select("en") and main.hud.local814("Freier Platz")=="Empty slot","HUD")
	main.new_name="Karte"
	ck(main.lang814.select("de") and main.new_name=="Karte" and main.hud.local814("Karte")=="Karte","identity")
	main.queue_free()
	await process_frame
	print("LANGUAGE814 checks=",checks," failures=",failed)
	quit(1 if failed else 0)
