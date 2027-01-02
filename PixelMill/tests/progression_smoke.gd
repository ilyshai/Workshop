extends SceneTree
func _initialize() -> void:
    call_deferred("run_check")
func run_check() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.sound_pool.clear()
    game.set_process(false)
    game.set_physics_process(false)
    game.start_game(true)
    assert(game.health == 100 and game.max_health() == 100)
    game.apply_damage(600)
    assert(game.health == 80)
    game.upgrades = 4
    assert(game.max_health() == 125)
    game.health = 100
    game.use_med_potion()
    assert(game.health == 125)
    game.upgrades = 2
    game.use_vision()
    assert(game.vision_time == 30.0 and game.vision_cooldown == 60.0)
    game.update_player_combat(0.01)
    game.vision_time = 0.0
    game.use_vision()
    assert(game.vision_time == 0.0, "Vision has a cooldown")
    game.upgrades = 4
    game.hero = Vector2(400, game.FLOOR)
    game.enemy_alive = true
    game.boss_active = false
    game.enemy_x = 450
    game.enemy_hp = 100
    game.hero_hurt_time = 0
    game.attack_cooldown = 0
    game.attack_time = 0
    game.combo_window = 0
    game.rng.seed = 12345
    game.charged_next = true
    game.perform_octagon_attack()
    assert(game.current_charged)
    var before: int = game.enemy_hp
    game.update_player_combat(0.24)
    assert(before - game.enemy_hp in [2,4], "Charged strike is double normal, before critical")
    game.upgrades = 5
    game.health = 110
    game.save_game()
    game.health = 1
    game.load_game()
    assert(game.health == 110 and game.max_health() == 125)
    game.room = 49
    game.boss_active = true
    game.enemy_alive = true
    game.enemy_hp = 1
    game.final_phase_started = false
    game.earned_boss_rewards.assign([0,1,2,3])
    game.damage_enemy(1)
    assert(game.final_phase_started and game.mode == "cutscene" and game.enemy_alive)
    for i in range(4): game.advance_boss_cutscene()
    assert(game.mode == "play" and game.upgrades == 5)
    game.map_visible = true
    game.notification(CanvasItem.NOTIFICATION_DRAW)
    print("PASS: health, upgrades, charge, vision cooldown, save/load, final boss transition")
    game.queue_free()
    await process_frame
    quit()
