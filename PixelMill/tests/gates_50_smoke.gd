extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.start_game(true)
    game.mode = "play"
    game.room = 2
    game.enter_room()
    var crop: Rect2 = game.Backdrops.source_rect(0, 2)
    game.hero.x = 200
    game.notification(CanvasItem.NOTIFICATION_DRAW)
    game.hero.x = 800
    game.notification(CanvasItem.NOTIFICATION_DRAW)
    assert(game.Backdrops.source_rect(0, 2) == crop)
    game.enemy_alive = true
    game.turrets.clear()
    assert(not game.move_corridor(1) and game.room == 2)
    game.enemy_alive = false
    game.turrets.append({"x":390.0,"hp":2,"timer":2.0,"flash":0.0})
    assert(not game.move_corridor(1), "Active turrets keep exit closed")
    game.turrets.clear()
    game.hero.x = 964
    assert(game.move_corridor(1) and game.room == 3)
    for room in [0, 10, 20, 30, 40]:
        game.room = room
        game.enter_room()
        game.notification(CanvasItem.NOTIFICATION_DRAW)
        game.enemy_alive = false
        game.turrets.clear()
        game.notification(CanvasItem.NOTIFICATION_DRAW)
    print("PASS: fixed backdrop crop; exits locked until defenders gone; five gate zones draw in both states")
    game.queue_free()
    await process_frame
    quit()
