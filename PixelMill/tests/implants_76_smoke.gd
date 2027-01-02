extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://endless.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.sound_pool.clear()
    game.profile["health"] = 0
    game.profile["damage"] = 0
    for key in ["back", "eyes", "legs", "arm", "neck"]: game.profile["implant_" + key] = 0
    assert(game.max_health() == 62 and game.max_energy() == 100.0)
    game.profile.implant_eyes = 3
    assert(game.max_health() == 137 and game.max_energy() == 250.0)
    game.profile.implant_back = 3
    assert(is_equal_approx(game.pulse_radius(), 266.5))
    assert(game.pulse_damage() == 4)
    game.hero = Vector2(400, game.FLOOR)
    assert(game.pulse_hits_point(game.hero + Vector2(260, -48)))
    assert(not game.pulse_hits_point(game.hero + Vector2(270, -48)))
    game.profile.implant_arm = 1
    game.profile.implant_neck = 1
    game.current_critical = false
    assert(is_equal_approx(game.attack_multiplier(), 1.25))
    game.current_critical = true
    assert(is_equal_approx(game.attack_multiplier(), 2.75) and game.attack_damage(10) == 28)
    game.profile.implant_legs = 3
    game.enemy_alive = true
    game.boss_active = false
    game.enemy_type = 10
    game.primary_special = {}
    game.enemy_x = 450
    game.enemy_hp = 100
    game.turrets.clear()
    game.additional_enemies.clear()
    game.dash_hit_ids.clear()
    game.damage_dash_targets(410, 460)
    assert(game.enemy_hp == 80)
    game.damage_dash_targets(410, 460)
    assert(game.enemy_hp == 80)
    game.enemy_alive = false
    game.additional_enemies.assign([{"x": 450.0, "hp": 100, "type": 10, "cooldown": 1.0, "windup": 0.0, "stagger": 0.0, "facing": -1.0, "flash": 0.0}])
    game.dash_hit_ids.clear()
    game.damage_dash_targets(410, 460)
    game.damage_dash_targets(410, 460)
    assert(game.additional_enemies[0].hp == 80)
    var shop = load("res://shop.tscn").instantiate()
    root.add_child(shop)
    await process_frame
    for i in range(4):
        var r: Rect2 = shop.weapon_card(i)
        assert(r.size.x > r.size.y)
    for tab in [0, 1]:
        shop.tab = tab
        shop.notification(CanvasItem.NOTIFICATION_DRAW)
    print("PASS: implant radius, damage, max HP/energy, crit, dash and horizontal shop")
    game.queue_free()
    shop.queue_free()
    quit()
