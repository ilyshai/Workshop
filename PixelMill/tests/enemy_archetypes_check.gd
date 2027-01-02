extends SceneTree
func _initialize() -> void: call_deferred("run_check")
func run_check() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.sound_pool.clear()
    var shifts := []
    for kind in range(5):
        game.start_game(true)
        game.set_process(false)
        game.set_physics_process(false)
        game.hero = Vector2(400, game.FLOOR)
        game.enemy_x = 460
        game.enemy_alive = true
        game.boss_active = false
        game.enemy_type = kind
        game.enemy_hp = 20
        game.enemy_attack_cooldown = 0
        game.invulnerable = 0
        game.health = game.MAX_HEALTH
        game.enemy_projectiles.clear()
        game.projectile_directions.clear()
        game.update_regular_enemy(0.01)
        assert(game.enemy_state == "windup")
        assert(game.health == game.MAX_HEALTH)
        game.update_regular_enemy(0.25)
        assert(game.health == game.MAX_HEALTH)
        var before: float = game.enemy_x
        game.update_regular_enemy(0.36)
        shifts.append(absf(game.enemy_x - before))
        if kind == 2:
            assert(game.enemy_projectiles.size() == 1)
            assert(game.health == game.MAX_HEALTH)
        else:
            assert(game.health == game.MAX_HEALTH - 20)
        game.update_regular_enemy(0.5)
        assert(game.health == (game.MAX_HEALTH if kind == 2 else game.MAX_HEALTH - 20))
        assert(game.enemy_recovery > 0)
    assert(shifts == [8.0, 20.0, 0.0, 14.0, 4.0])
    print("PASS five archetypes: announced windup, distinct lunge/projectile, single impact, recovery")
    game.free()
    quit()
