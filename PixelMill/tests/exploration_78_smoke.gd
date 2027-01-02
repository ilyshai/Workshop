extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.sound_pool.clear()
    game.start_game(true)
    game.difficulty = 0
    for i in range(50):
        game.room = i
        game.enter_room()
        if not game.boss_active: assert(game.enemy_type in game.ACTIVE_ENEMIES)
        assert(game.turrets.is_empty())
    game.room = 7
    game.health = 1
    game.looted_ids.erase("rest:7")
    game.enter_room()
    assert(not game.enemy_alive and game.hazards.is_empty() and game.health == 36)
    game.health = 1
    game.enter_room()
    assert(game.health == 1)
    game.explored_sectors.assign([0])
    var point := Vector2(175, 126) + Vector2(game.room_map_cell(0)) * Vector2(62, 30) + Vector2(10, 10)
    assert(game.handle_map_tap(point) and game.map_marks.has(0))
    game.upgrades = 0
    game.campaign_shop_profile["implant_arm"] = 0
    game.campaign_shop_profile["implant_eyes"] = 0
    assert(game.branch_destination(game.branch_anchor(4)) == -1)
    game.campaign_shop_profile["implant_arm"] = 1
    assert(game.branch_destination(game.branch_anchor(4)) == game.branch_first(4))
    assert(game.branch_destination(game.branch_anchor(1)) == -1)
    game.campaign_shop_profile["implant_eyes"] = 1
    assert(game.branch_destination(game.branch_anchor(1)) == game.branch_first(1))
    game.control_scale = 1.2
    game.ACTION_ATTACK = Vector2(760, 460)
    game.save_controls()
    game.ACTION_ATTACK = Vector2(884, 483)
    game.control_scale = 1.0
    game.load_controls()
    assert(game.ACTION_ATTACK == Vector2(760, 460) and is_equal_approx(game.control_scale, 1.2))
    var endless = load("res://endless.tscn").instantiate()
    root.add_child(endless)
    await process_frame
    endless.set_process(false)
    endless.set_physics_process(false)
    for i in range(40):
        endless.boss_active = false
        endless.setup_enemy()
        assert(endless.enemy_type in endless.ACTIVE_ENEMIES)
    print("PASS: active enemies, rest rooms, map marks, saved control layout")
    game.queue_free()
    endless.queue_free()
    quit()
