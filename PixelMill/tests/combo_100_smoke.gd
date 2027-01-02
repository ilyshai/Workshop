extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.start_game(true)
    game.cinematics.finish(true)
    game.sound_pool.clear()
    for direction in [-1, 1]:
        game.hero = Vector2(400, game.FLOOR)
        game.vel = Vector2.ZERO
        game.facing = direction
        game.weapon_index = 2
        game.energy = 100
        game.combo_window = 0
        game.attack_time = 0
        game.attack_cooldown = 0
        game.hero_hurt_time = 0
        game.block_held = false
        game.enemy_alive = true
        game.boss_active = false
        game.enemy_x = game.hero.x + direction * 50
        game.enemy_hp = 500
        game.turrets.clear()
        for strike in range(3):
            var before_hp: int = game.enemy_hp
            game.perform_octagon_attack()
            game.current_critical = false
            assert(game.combo_step == strike)
            assert(is_equal_approx(game.energy, 95.0 - strike * 5.0))
            game.update_player_combat(game.attack_duration * 0.37)
            assert(game.enemy_hp == before_hp)
            game.update_player_combat(game.attack_duration * 0.03)
            assert(game.enemy_hp == before_hp - 5)
            game.update_player_combat(game.attack_duration)
            assert(game.enemy_hp == before_hp - 5)
        game.attack_time = 0
        game.attack_cooldown = 0
        game.enemy_x = game.hero.x - direction * 50
        var before_hp: int = game.enemy_hp
        game.perform_octagon_attack()
        game.current_critical = false
        game.update_player_combat(game.attack_duration)
        assert(game.enemy_hp == before_hp)
    print("PASS: three fists attacks, left/right, energy, contact timing, one hit, no rear hit")
    game.queue_free()
    await process_frame
    quit()
