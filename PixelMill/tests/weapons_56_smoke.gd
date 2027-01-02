extends SceneTree
func _initialize() -> void: call_deferred("run")
func reset_fight(g) -> void:
    g.mode = "play"
    g.paused = false
    g.map_visible = false
    g.inventory_visible = false
    g.room = 1
    g.enter_room()
    g.mode = "play"
    g.hazards.clear()
    g.turrets.clear()
    g.platforms.clear()
    g.hero = Vector2(400, g.FLOOR)
    g.enemy_x = 500
    g.enemy_hp = 100
    g.enemy_alive = true
    g.boss_active = false
    g.attack_cooldown = 0
    g.attack_time = 0
    g.combo_window = 0
    g.combat_hitstop = 0
    g.weapon_special_cooldowns = [0.0,0.0,0.0,0.0,0.0]
func run() -> void:
    var g = load("res://main.tscn").instantiate()
    root.add_child(g)
    await process_frame
    g.set_process(false)
    g.set_physics_process(false)
    g.start_game(true)
    g.sound_pool.clear()
    reset_fight(g)
    g.weapon_index = 3
    g.facing = 1
    g.charged_next = false
    g.perform_octagon_attack()
    g.update_player_combat(g.attack_duration * 0.4)
    assert(g.enemy_hp == 99, "Tap uses normal spear damage")
    reset_fight(g)
    g.weapon_index = 3
    g.facing = 1
    g.charged_next = true
    g.spear_pending_run = false
    g.perform_octagon_attack()
    assert(not g.current_charged, "Standing charge remains a normal thrust")
    reset_fight(g)
    for direction in [-1, 1]:
        g.weapon_index = 3
        g.facing = direction
        g.hero.x = 400
        g.enemy_x = 400 + direction * 100
        g.enemy_hp = 100
        g.enemy_alive = true
        g.attack_time = 0
        g.attack_cooldown = 0
        g.weapon_special_cooldowns[3] = 0
        g.charged_next = true
        g.spear_pending_run = true
        g.perform_octagon_attack()
        assert(g.spear_running_strike and g.spear_lunge_time > 0)
        g.update_player_combat(g.attack_duration * 0.4)
        assert(g.enemy_hp == 97, "Running charged thrust deals increased damage")
    reset_fight(g)
    g.enemy_alive = false
    g.weapon_index = 3
    g.joystick_axis = 1.0
    g.attack_held = true
    for i in range(36): g._physics_process(0.016)
    assert(g.attack_charge >= g.CHARGE_SECONDS and g.spear_run_time >= 0.30)
    var release := InputEventKey.new()
    release.keycode = KEY_J
    release.pressed = false
    g._input(release)
    assert(g.attack and g.spear_pending_run)
    g._physics_process(0.016)
    assert(g.spear_running_strike)
    reset_fight(g)
    g.weapon_index = 3
    g.attack_held = true
    g.attack_touch_index = 42
    g.attack_charge = 0.55
    g.spear_run_time = 0.30
    var touch := InputEventScreenTouch.new()
    touch.index = 42
    touch.pressed = false
    g._input(touch)
    assert(g.attack and g.spear_pending_run, "Touch release retains running charge")
    reset_fight(g)
    g.weapon_index = 3
    g.attack_held = true
    g.spear_run_time = 0.5
    g.spear_pending_run = true
    g.invulnerable = 0
    g.apply_damage(500)
    assert(not g.attack_held and not g.spear_pending_run and g.spear_run_time == 0.0, "Damage cancels charge")
    reset_fight(g)
    g.weapon_index = 4
    g.attack_weapon_index = 4
    g.attack_facing = 1
    g.current_charged = false
    g.enemy_x = 650
    g.resolve_weapon_hit()
    assert(g.player_discs.size() == 1 and g.enemy_hp == 100, "No instant disk hit")
    g.update_player_discs(0.1)
    assert(g.enemy_hp == 100)
    g.update_player_discs(0.5)
    assert(g.enemy_hp == 99 and g.player_discs.is_empty(), "Swept collision hits once")
    reset_fight(g)
    g.weapon_index = 4
    g.attack_weapon_index = 4
    g.attack_facing = 1
    g.enemy_x = 650
    g.turrets.append({"x":500.0,"hp":2,"timer":2.0,"flash":0.0})
    g.resolve_weapon_hit()
    g.update_player_discs(0.5)
    assert(g.enemy_hp == 100 and g.turrets[0].hp == 1, "Nearest target is hit first")
    reset_fight(g)
    g.weapon_index = 4
    g.attack_weapon_index = 4
    g.attack_facing = 1
    g.hero.y = g.FLOOR - 140
    g.resolve_weapon_hit()
    g.update_player_discs(0.5)
    assert(g.enemy_hp == 100, "Disc misses targets far below")
    g.paused = true
    var old_pos: Vector2 = g.player_discs[0].pos
    g._physics_process(0.1)
    assert(g.player_discs[0].pos == old_pos, "Paused disc does not move")
    g.paused = false
    g.enter_room()
    assert(g.player_discs.is_empty(), "Transition clears discs")
    print("PASS: spear tap, stationary and running charge, both directions, keyboard release, disc flight, swept target, height, pause and reset")
    g.queue_free()
    await process_frame
    quit()
