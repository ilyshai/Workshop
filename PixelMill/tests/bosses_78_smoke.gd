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
    game.hero = Vector2(400, game.FLOOR)
    game.enemy_x = 500
    game.room = 9
    game.enemy_hp = 50
    game.beast_bosses.reset()
    game.beast_bosses.update(game, 0.01)
    assert(game.beast_bosses.minions.size() == 2)
    game.notification(CanvasItem.NOTIFICATION_DRAW)
    game.health = 100
    game.invulnerable = 0
    game.enemy_x = 450
    game.beast_bosses.charge = 1
    game.beast_bosses.charge_dir = -1
    game.beast_bosses.charge_hit = false
    game.beast_bosses.update(game, 0.01)
    assert(game.health == 75)
    game.beast_bosses.reset()
    game.room = 19
    game.hero.x = 150
    game.enemy_x = 700
    game.beast_bosses.update(game, 0.01)
    assert(game.beast_bosses.special > 9.0)
    game.beast_bosses.update(game, 10.0)
    assert(game.beast_bosses.boxes.size() == 1)
    game.hero.x = game.enemy_x - 40
    game.beast_bosses.primary = 0
    game.beast_bosses.update(game, 0.01)
    assert(game.beast_bosses.grip)
    game.health = 100
    game.invulnerable = 0
    game.beast_bosses.update(game, 2.0)
    assert(game.health == 75)
    game.beast_bosses.jump_pressed()
    assert(not game.beast_bosses.grip)
    game.beast_bosses.reset()
    game.room = 29
    game.enemy_x = 500
    game.hero.x = 450
    game.health = 100
    game.invulnerable = 0
    game.block_held = true
    game.beast_bosses.dive_warning = 0.1
    game.beast_bosses.update(game, 0.2)
    assert(game.health == 100)
    game.block_held = false
    game.beast_bosses.reset()
    game.room = 39
    game.hero.x = 400
    game.beast_bosses.update(game, 0.01)
    assert(game.beast_bosses.altitude > 0 and game.beast_bosses.special > 9)
    game.beast_bosses.special = 0
    game.beast_bosses.update(game, 0.01)
    assert(game.beast_bosses.dive_warning > 0)
    game.health = 100
    game.invulnerable = 0
    game.beast_bosses.update(game, 1.1)
    assert(game.health == 60 and game.beast_bosses.ground_time > 0)
    game.beast_bosses.reset()
    game.room = 49
    game.enemy_hp = 500
    game.damage_enemy(10)
    assert(game.enemy_hp == 500)
    game.hero.x = 480
    for i in range(5):
        game.enemy_x = 480
        game.beast_bosses.charge = 3
        game.beast_bosses.charge_dir = 1
        game.beast_bosses.charge_hit = true
        game.beast_bosses.update(game, 1.0)
    assert(game.beast_bosses.stunned == 10.0)
    game.damage_enemy(10)
    assert(game.enemy_hp == 490)
    print("PASS: wolf summon/ram, scorpion crate/grab, bear guard, dragon dive, stag stun")
    game.queue_free()
    quit()
