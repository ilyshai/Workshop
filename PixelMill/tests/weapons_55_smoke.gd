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
    assert(g.weapon_index == -1)
    for i in range(5):
        g.cycle_weapon()
        assert(g.weapon_index == i)
        assert(g.WeaponCatalog.get_weapon(i).size() > 0)
        g.mode = "play"
        g.hero = Vector2(400, g.FLOOR)
        g.facing = 1
        g.enemy_x = 450
        g.enemy_hp = 100
        g.enemy_alive = true
        g.boss_active = false
        g.attack_time = 0
        g.attack_cooldown = 0
        g.combo_window = 0
        g.charged_next = false
        g.perform_octagon_attack()
        var expected: int = int(g.WeaponCatalog.get_weapon(i)["damage"])
        g.update_player_combat(g.attack_duration * 0.4)
        if i == 4: g.update_player_discs(0.01)
        assert(g.enemy_hp == 100 - expected, "Normal damage uses selected weapon")
        g.attack_time = 0
        g.attack_cooldown = 0
        g.enemy_hp = 100
        g.charged_next = true
        if i == 3: g.spear_pending_run = true
        g.perform_octagon_attack()
        assert(g.current_charged)
        g.update_player_combat(g.attack_duration * 0.4)
        if i == 4: g.update_player_discs(0.01)
        var bonus := 1 if i == 3 else 0
        assert(g.enemy_hp == 100 - int(g.WeaponCatalog.get_weapon(i)["special_damage"]) - bonus)
        assert(g.weapon_special_cooldowns[i] > 0)
        g.attack_time = 0
        g.attack_cooldown = 0
        g.charged_next = true
        if i == 3: g.spear_pending_run = true
        g.perform_octagon_attack()
        assert(not g.current_charged, "Cooldown falls back to normal attack")
        g.attack_time = 0
        g.attack_cooldown = 0
        g.notification(CanvasItem.NOTIFICATION_DRAW)
    g.cycle_weapon()
    assert(g.weapon_index == -1)
    g.weapon_index = 1
    g.enemy_x = 350
    g.hero.x = 400
    g.enemy_hp = 100
    g.attack_weapon_index = 1
    g.attack_facing = 1
    g.current_charged = false
    g.resolve_weapon_hit()
    assert(g.enemy_hp == 98, "Hammer normal hit affects area behind hero")
    g.inventory_visible = true
    g.weapon_index = -1
    var touch := InputEventScreenTouch.new()
    touch.pressed = true
    touch.index = 7
    touch.position = Vector2(300, 370)
    g._input(touch)
    assert(g.weapon_index == 0 and g.inventory_visible, "Touch changes weapon without closing inventory")
    touch.pressed = false
    g._input(touch)
    g.inventory_visible = false
    g.weapon_index = 4
    g.save_game()
    g.weapon_index = -1
    g.load_game()
    assert(g.weapon_index == 4)
    print("PASS: five weapon stats, charged attacks, cooldown, hammer area, selection and saving")
    g.queue_free()
    await process_frame
    quit()
