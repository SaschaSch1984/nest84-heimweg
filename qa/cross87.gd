extends SceneTree
func _initialize():call_deferred("run")
func run():
 var tmp=OS.get_environment("XDG_DATA_HOME")
 if not tmp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(tmp+"/") or FileAccess.file_exists("user://heimweg_e2_0816_1.sav"):
  quit(3)
  return
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 await process_frame
 await g.begin(0)
 g.set_process(false)
 g.show_screen("")
 var id=g.inv.arsenal.lookup.get("user/schmiede.nord.silberwams",-1)
 print(g.packs87.included,g.packs87.drops,g.packs87.notes)
 var status=(id<0 or g.packs87.drops.get("bestien.nord.silberwolf",[-5])[0]!=id or not g.packs87.notes.is_empty())
 if not status:
  g.packs87.drops["bestien.nord.silberwolf"][1]=1000000
  g.a=Vector2(-320,125)
  g.battle.spawn("bestien.nord.silberwolf",g.a+Vector2(3,0))
  g.battle._damage(g.units.back(),9999999,g.GOLD)
  print("cross-pack ownership ",g.inv.have(id))
  status=g.inv.have(id)!=1
 for n in g.soundbanks:n.stop()
 await create_timer(.2).timeout
 g.queue_free()
 await process_frame
 quit(1 if status else 0)
