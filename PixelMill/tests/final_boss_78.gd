extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.sound_pool.clear()
    game.start_game(true)
    game.room = 49
    game.boss_active = true
    game.enemy_alive = true
    game.enemy_hp = 1
    game.beast_bosses.stunned = 1
    game.damage_enemy(1)
    assert(not game.enemy_alive and game.enemy_hp == 0)
    assert(game.earned_boss_rewards.has(4))
    print("PASS: stunned final boss defeat and reward")
    game.queue_free()
    quit()
