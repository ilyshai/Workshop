extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var g = load("res://main.tscn").instantiate()
    root.add_child(g)
    await process_frame
    g.set_process(false); g.set_physics_process(false)
    g.start_game(true); g.cinematics.finish(true)
    assert(g.ACTIVE_ENEMIES == [20, 21, 22, 23])
    for entry in [[0, 21], [10, 20], [20, 22], [30, 23]]:
        g.room = entry[0]; g.defeated_rooms.clear(); g.enter_room()
        assert(not g.boss_active and g.enemy_type == entry[1])
    for boss_room in g.BOSS_ROOMS:
        g.room = boss_room; g.defeated_rooms.clear(); g.enter_room()
        assert(g.boss_active and g.enemy_max_health() == ceili(500.0 * [1.0, 1.5, 2.0][g.difficulty]))
    for kind in g.ACTIVE_ENEMIES:
        g.room = 0; g.defeated_rooms.clear(); g.enter_room()
        g.enemy_type = kind; g.boss_active = false; g.enemy_alive = true
        g.hero = Vector2(400, g.FLOOR)
        g.enemy_x = 470 if kind == 21 else 540
        g.enemy_hp = 150 if kind == 23 else 100
        g.enemy_stagger = 0; g.enemy_attack_cooldown = 0; g.enemy_attack_timer = 0
        g.enemy_projectiles.clear(); g.invulnerable = 0
        g.update_regular_enemy(0.01)
        assert(g.enemy_state == "windup")
        for i in range(100): g.update_regular_enemy(0.02)
        if kind != 21: assert(not g.enemy_projectiles.is_empty())
        var before: int = g.enemy_hp
        g.damage_enemy(5)
        assert(g.enemy_hp == before - 5)
        var old_kills: int = g.kills
        var old_scrap: int = g.scrap
        g.damage_enemy(g.enemy_hp)
        assert(not g.enemy_alive and g.kills == old_kills + 1 and g.scrap == old_scrap + 1)
    print("PASS: four campaign types, five bosses retain health, AI windups, ranged projectiles, enemy damage")
    g.queue_free(); await process_frame; quit()
