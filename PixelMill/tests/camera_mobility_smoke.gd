extends SceneTree
func _initialize() -> void:
    call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.start_game(true)
    assert(is_equal_approx(game.HERO_HURTBOX_SCALE, 0.75))
    game.mode = "play"
    game.hero.x = 850.0
    var before: float = game.camera_x
    game._process(0.1)
    assert(game.camera_x > before, "Camera follows player to the right")
    game.room = 2
    game.enter_room()
    game.enemy_alive = false
    game.turrets.clear()
    assert(game.travel_back())
    assert(game.camera_x > 480.0, "Camera resets at the entry side")
    game.notification(CanvasItem.NOTIFICATION_DRAW)
    print("PASS: camera tracking, transition positioning, hurtbox scaling constant")
    game.queue_free()
    await process_frame
    quit()
