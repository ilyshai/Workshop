extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var g = load("res://main.tscn").instantiate()
    root.add_child(g)
    await process_frame
    g.set_process(false)
    g.set_physics_process(false)
    g.start_game(true)
    g.sound_pool.clear()
    g.room = 9
    g.enter_room()
    g.mode = "play"
    g.enemy_alive = true
    g.boss_active = true
    g.enemy_hp = 1
    g.damage_enemy(1)
    assert(g.earned_boss_rewards.has(0) and g.mode == "cutscene")
    for i in range(4): g.advance_boss_cutscene()
    assert(g.upgrades == 1 and g.max_health() == 125 and not g.has_cyber_arm())
    g.mode = "play"
    g.room = 0
    g.boss_active = false
    g.enemy_alive = true
    g.enemy_x = 500
    g.hero = Vector2(400, g.FLOOR)
    g.enemy_hp = 10
    g.pulse_cooldown = 0
    g.use_pulse()
    assert(g.enemy_hp == 8 and g.pulse_cooldown > 0)
    g.use_pulse()
    assert(g.enemy_hp == 8, "Cooldown prevents double hit")
    g.upgrades = 0
    g.pulse_cooldown = 0
    g.use_pulse()
    assert(g.enemy_hp == 8, "Pulse is locked before first boss")
    var old := ConfigFile.new()
    old.set_value("progress", "upgrades", 1)
    old.set_value("progress", "room", 10)
    old.set_value("progress", "health", 100)
    old.set_value("progress", "health_scale", 100)
    assert(old.save("user://deadworkshop_alpha_2_6_50_rooms.cfg") == OK)
    g.load_game()
    assert(g.legacy_arm and g.has_cyber_arm(), "Old saves retain the cyber arm")
    g.save_game()
    g.legacy_arm = false
    g.load_game()
    assert(g.legacy_arm, "Migration persists")
    print("PASS: spider reward, impulse, cooldown, early lock and old-save migration")
    g.queue_free()
    await process_frame
    quit()
