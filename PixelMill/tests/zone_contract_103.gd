extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var g = load("res://main.tscn").instantiate()
    root.add_child(g); await process_frame
    g.set_process(false); g.set_physics_process(false)
    g.start_game(true); g.cinematics.finish(true)
    var result := []
    for index in range(g.WORLD_ROOMS):
        g.room = index; g.defeated_rooms.clear(); g.enter_room()
        var platforms := []
        for p in g.platforms: platforms.append([p.position.x,p.position.y,p.size.x,p.size.y])
        result.append({"room":index,"sector":g.room_sector(index),"floor":g.FLOOR,"platforms":platforms,"prev":g.previous_corridor_room(index),"next":g.next_corridor_room(index),"boss":g.boss_active,"enemy":g.enemy_type})
    var f := FileAccess.open(OS.get_environment("DW_CONTRACT_OUTPUT"), FileAccess.WRITE)
    assert(f != null)
    f.store_string(JSON.stringify(result)); f.close()
    print("PASS: exported geometry and transitions for ", result.size(), " rooms")
    g.queue_free(); await process_frame; quit()
