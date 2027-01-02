extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.mode = "menu"
    game.menu_pending = 0
    game.menu_flash = 0.0
    game._process(0.01)
    assert(game.mode == "loading")
    game.notification(CanvasItem.NOTIFICATION_DRAW)
    game._process(0.5)
    assert(game.mode == "loading")
    game._process(0.7)
    assert(game.mode == "play" and game.room == 0)
    assert(game.menu_art.get_width() > 0)
    game.mode = "menu"
    game.notification(CanvasItem.NOTIFICATION_DRAW)
    print("PASS: menu, loading transition, new game and background asset")
    game.queue_free()
    await process_frame
    quit()
