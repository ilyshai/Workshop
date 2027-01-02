extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var g = load("res://endless.tscn").instantiate()
    root.add_child(g)
    await process_frame
    g.set_process(false); g.set_physics_process(false)
    var seen := {}
    for room in range(1, 31):
        g.endless_room = room
        g.enter_endless_room()
        if not g.boss_active:
            assert(g.enemy_type in [20, 21, 22, 23])
            seen[g.enemy_type] = true
        else: assert(g.enemy_hp == g.spawned_max_hp)
        for bot in g.additional_enemies:
            assert(int(bot["type"]) in [20, 21, 22, 23])
            seen[int(bot["type"])] = true
    assert(seen.size() == 4)
    print("PASS: endless primary and additional spawns use four types; boss health unchanged")
    g.queue_free(); await process_frame; quit()
