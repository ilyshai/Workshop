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
    game.boss_active = true
    game.enemy_alive = true
    game.enemy_hp = 500
    game.hero = Vector2(300, game.FLOOR)
    game.enemy_x = 600
    game.room = 9
    game.beast_bosses.reset()
    game.beast_bosses.special = 0.01
    game.beast_bosses.update(game, 0.02)
    assert(game.beast_bosses.projectiles.size() == 1)
    game.beast_bosses.reset()
    game.room = 39
    game.beast_bosses.update(game, 0.01)
    game.beast_bosses.projectiles.clear()
    game.beast_bosses.projectiles.append({"x":600.0,"y":game.FLOOR-10.0,"vx":0.0,"vy":220.0,"damage":20,"split":true})
    game.beast_bosses.update(game, 0.1)
    assert(game.beast_bosses.waves.size() == 2)
    game.health = 100
    game.invulnerable = 0
    game.hero = Vector2(600, game.FLOOR - 100)
    game.beast_bosses.waves.clear()
    game.beast_bosses.waves.append({"x":600.0,"v":0.0,"damage":25})
    game.beast_bosses.update(game, 0.1)
    assert(game.health == 100)
    game.hero.y = game.FLOOR
    game.beast_bosses.update(game, 0.1)
    assert(game.health == 75)
    game.beast_bosses.reset()
    game.room = 29
    game.enemy_x = 500
    game.hero.x = 450
    game.health = 100
    game.invulnerable = 0
    game.dash_time = 0.1
    game.beast_bosses.dive_warning = 0.01
    game.beast_bosses.update(game, 0.02)
    assert(game.health == 100)
    game.mode = "controls"
    var initial: Vector2 = game.ACTION_ATTACK
    var down := InputEventScreenTouch.new()
    down.index = 4
    down.pressed = true
    down.position = initial * game.get_viewport_rect().size / Vector2(game.W, game.H)
    game._input(down)
    var drag := InputEventScreenDrag.new()
    drag.index = 4
    drag.position = Vector2(760, 460) * game.get_viewport_rect().size / Vector2(game.W, game.H)
    game._input(drag)
    assert(game.ACTION_ATTACK.distance_to(Vector2(760, 460)) < 0.1)
    down.pressed = false
    game._input(down)
    game.ACTION_ATTACK = initial
    game.load_controls()
    assert(game.ACTION_ATTACK.distance_to(Vector2(760, 460)) < 0.1)
    print("PASS: wolf fireball, dragon projectile split/jump, bear dodge, touch control dragging")
    game.queue_free()
    quit()
