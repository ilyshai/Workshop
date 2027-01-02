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
    game.difficulty = 0
    game.enemy_alive = true
    game.boss_active = false
    game.enemy_hp = 100
    game.hero = Vector2(500, game.FLOOR)
    game.enemy_x = 550
    game.enemy_type = 7
    game.enemy_attack_cooldown = 0
    game.primary_special = {}
    game.update_regular_enemy(0.01)
    game.update_regular_enemy(0.7)
    assert(game.primary_special.attached)
    game.damage_enemy(20)
    assert(game.enemy_hp == 100)
    game.parry_cooldown = 3.0
    game.use_parry()
    assert(not game.primary_special.attached and game.primary_special.stun == 5.0)
    game.damage_enemy(20)
    assert(game.enemy_hp == 80)
    var endless = load("res://endless.tscn").instantiate()
    root.add_child(endless)
    await process_frame
    endless.set_process(false)
    endless.set_physics_process(false)
    endless.sound_pool.clear()
    endless.difficulty = 0
    endless.hero = Vector2(500, endless.FLOOR)
    endless.health = 100
    endless.enemy_alive = false
    endless.additional_enemies.assign([{"x": 550.0, "hp": 100, "type": 7, "cooldown": 0.0, "windup": 0.0, "stagger": 0.0, "facing": -1.0, "flash": 0.0}])
    endless._physics_process(0.01)
    endless._physics_process(0.7)
    assert(endless.additional_enemies[0].attached)
    endless.use_parry()
    assert(not endless.additional_enemies[0].attached and endless.additional_enemies[0].stun == 5.0)
    print("PASS: primary and additional riveter latch, immunity, block and vulnerability")
    game.queue_free()
    endless.queue_free()
    await create_timer(0.5).timeout
    quit()
