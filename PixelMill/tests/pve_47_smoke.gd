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
    g.room = 12
    g.enter_room()
    g.mode = "play"
    g.hero = Vector2(400, g.FLOOR)
    g.enemy_x = 500
    g.enemy_alive = true
    g.boss_active = false
    g.enemy_type = 2
    g.enemy_hp = 20
    g.enemy_attack_cooldown = 0
    g.enemy_projectiles.clear()
    g.projectile_directions.clear()
    g.update_regular_enemy(0.01)
    g.update_regular_enemy(0.6)
    assert(g.enemy_projectiles.size() == 1 and g.enemy_burst_left == 2)
    g.update_enemy_burst(0.22)
    g.update_enemy_burst(0.22)
    assert(g.enemy_projectiles.size() == 3 and g.enemy_burst_left == 0)
    g.enemy_burst_left = 2
    g.damage_enemy(1)
    assert(g.enemy_burst_left == 0, "Hit interrupts the burst")
    g.enemy_alive = false
    g.turrets.clear()
    g.hazards.clear()
    g.health = 50
    g.pickup_streak = 0
    g.loot_items.assign([{"id":"test1", "x":400.0,"y":g.FLOOR}, {"id":"test2", "x":400.0,"y":g.FLOOR}, {"id":"test3", "x":400.0,"y":g.FLOOR}])
    g.update_level_systems(0.01)
    assert(g.health == 60 and g.loot_items.is_empty())
    print("PASS: enemy burst, interrupt, three-item healing")
    g.queue_free()
    await process_frame
    quit()
