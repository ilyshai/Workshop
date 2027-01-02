extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var g = load("res://main.tscn").instantiate()
    root.add_child(g)
    await process_frame
    g.set_process(false)
    g.set_physics_process(false)
    g.sound_pool.clear()
    g.start_game(true)
    g.mode = "play"
    for d in range(3):
        g.difficulty = d
        g.upgrades = 0
        g.room = 0
        g.boss_active = false
        assert(g.max_health() == 50)
        assert(g.enemy_max_health() == [4,6,8][d])
        g.boss_active = true
        assert(g.enemy_max_health() == [24,36,48][d])
        g.boss_active = false
        g.health = 50
        g.invulnerable = 0
        g.parry_window = 0
        g.shield_time = 0
        g.block_held = false
        g.apply_damage(700)
        assert(g.health == 50 - [10,15,20][d])
    g.weapon_index = 2
    g.combo_window = 0
    for i in range(5):
        g.attack_time = 0
        g.hero_hurt_time = 0
        g.perform_octagon_attack()
        assert(g.fist_combo_step == i)
    g.attack_time = 0
    g.combo_window = 1
    g.perform_octagon_attack()
    assert(g.fist_combo_step == 0)
    for d in [1,2]:
        g.difficulty = d
        g.enemy_type = 0
        g.enemy_hp = 10
        g.enemy_x = 600
        g.hero = Vector2(500, g.FLOOR)
        g.attack_duration = 0.32
        g.attack_time = 0.32
        g.enemy_stagger = 0
        g.enemy_attack_timer = 0
        g.rng.seed = 42
        var seen := false
        for attempt in range(20):
            g.enemy_dodge_timer = 0
            g.enemy_dodge_cooldown = 0
            g.update_regular_enemy(0.01)
            if g.enemy_dodge_timer > 0:
                seen = true
                break
        assert(seen, "Robots can dodge on this difficulty")
    g.weapon_index = 4
    g.attack_weapon_index = 4
    g.attack_facing = 1
    g.current_charged = false
    g.player_discs.clear()
    g.hero = Vector2(100, g.FLOOR)
    g.resolve_weapon_hit()
    assert(g.player_discs.size() == 1 and g.player_discs[0].remaining == 320.0)
    print("PASS: difficulty health, damage, enemy health, dodge, five-hit combo, 5m disc range")
    g.queue_free()
    await process_frame
    quit()
