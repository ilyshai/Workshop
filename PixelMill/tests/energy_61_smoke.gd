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
    for entry in [[0,false,4.0],[0,true,10.0],[1,false,10.0],[1,true,25.0],[2,false,5.0],[2,true,5.0],[4,false,30.0],[4,true,30.0]]:
        g.weapon_index = entry[0]
        g.energy = 100
        g.attack_time = 0
        g.attack_cooldown = 0
        g.hero_hurt_time = 0
        g.block_held = false
        g.weapon_special_cooldowns = [0.0,0.0,0.0,0.0,0.0]
        g.charged_next = entry[1]
        g.perform_octagon_attack()
        assert(is_equal_approx(g.energy, 100.0 - entry[2]), "Correct energy cost")
        assert(g.attack_time > 0)
    g.weapon_index = 1
    g.energy = 24
    g.attack_time = 0
    g.weapon_special_cooldowns[1] = 0
    g.charged_next = true
    g.perform_octagon_attack()
    assert(g.energy == 24 and g.attack_time == 0 and g.weapon_special_cooldowns[1] == 0)
    g.weapon_index = 2
    g.energy = 50
    g.energy_recovery_delay = 0
    g.mode = "play"
    g.combat_hitstop = 0
    g.enemy_alive = false
    g.turrets.clear()
    g.hazards.clear()
    g._physics_process(0.1)
    assert(is_equal_approx(g.energy, 51.0))
    g.weapon_index = 2
    g.cycle_weapon()
    assert(g.weapon_index == 4, "Removed spear is skipped")
    g.weapon_index = 3
    g.energy = 42
    g.save_game()
    g.load_game()
    assert(g.weapon_index == -1 and is_equal_approx(g.energy, 42.0))
    var e = load("res://endless.tscn").instantiate()
    root.add_child(e)
    await process_frame
    e.set_process(false)
    e.set_physics_process(false)
    e.sound_pool.clear()
    e.mode = "play"
    e.profile["damage"] = 0
    e.hero = Vector2(400, e.FLOOR)
    e.enemy_alive = true
    e.boss_active = false
    e.enemy_x = 500
    e.enemy_hp = 20
    e.total_enemies = 2
    e.additional_enemies.assign([{"x":520.0,"hp":5,"type":0,"cooldown":1.0,"windup":0.0,"stagger":0.0,"facing":-1.0,"flash":0.0}])
    e.player_discs.clear()
    e.attack_weapon_index = 4
    e.attack_facing = 1
    e.current_charged = false
    e.resolve_weapon_hit()
    e.update_player_discs(0.2)
    assert(e.enemy_hp == 17, "One damage plus two pulled enemies")
    assert(e.enemy_x == 430 and e.additional_enemies[0].x == 450)
    print("PASS: costs, insufficient energy, recovery, removed spear migration, two-enemy magnet bonus")
    g.queue_free()
    e.queue_free()
    await process_frame
    quit()
