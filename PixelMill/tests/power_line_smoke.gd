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
    game.hazards.clear()
    game.turrets.clear()
    game.loot_items.clear()
    game.hazards.append({"x": 500.0, "phase": 0.0, "kind": 0})
    game.hero = Vector2(500, game.FLOOR)
    game.health = 100
    game.elapsed = 0.55
    game.update_level_systems(0.01)
    assert(game.health == 100, "Warning is safe")
    game.notification(CanvasItem.NOTIFICATION_DRAW)
    game.elapsed = 0.8
    game.update_level_systems(0.01)
    assert(game.health == 80, "Contact with exposed cable during discharge causes damage")
    game.notification(CanvasItem.NOTIFICATION_DRAW)
    game.invulnerable = 0
    game.hero.x = 525
    game.update_level_systems(0.01)
    assert(game.health == 80, "Outside the marked damage zone is safe")
    game.hero.x = 500
    game.elapsed = 2.0
    game.update_level_systems(0.01)
    assert(game.health == 80, "Cable is safe after discharge")
    game.notification(CanvasItem.NOTIFICATION_DRAW)
    print("PASS: cable warning, active damage, safe range and inactive phase")
    game.queue_free()
    await process_frame
    quit()
