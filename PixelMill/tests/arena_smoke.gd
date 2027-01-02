extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.sound_pool.clear()
    for index in range(5):
        game.start_game(true)
        game.room = game.BOSS_ROOMS[index]
        game.enter_room()
        game.health = 100
        game.invulnerable = 0
        game.hero = Vector2(480, game.FLOOR)
        game.enemy_x = 700
        game.boss_arena.reset()
        game.boss_arena.update(game, 5.9)
        assert(game.health == 100, "Warnings do not damage")
        game.boss_arena.update(game, 1.4)
        assert(game.health == (100 if index == 4 else 80), "Expected arena hazard hit or safe lane")
        var health: int = game.health
        game.boss_arena.update(game, 0.2)
        assert(game.health == health, "Hazard fires once")
        game.notification(CanvasItem.NOTIFICATION_DRAW)
    print("PASS: five boss arenas: warning, safe lanes, single impact")
    game.queue_free()
    await process_frame
    quit()
