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
    assert(is_equal_approx(game.HERO_VISUAL_SCALE, 0.75))
    game.room = 0
    game.enter_room()
    game.enemy_alive = false
    game.turrets.clear()
    game.hero = Vector2(964, 280)
    game.vel = Vector2(200, -40)
    game.camera_x = 890
    assert(game.move_corridor(1))
    assert(game.room == 1 and game.hero == Vector2(4, 280))
    assert(game.vel == Vector2(200, -40) and game.camera_x == -70)
    game.enemy_alive = false
    game.turrets.clear()
    game.hero.x = -3
    game.camera_x = 30
    assert(game.move_corridor(-1))
    assert(game.room == 0 and game.hero.x == 957 and game.camera_x == 990)
    assert(game.previous_corridor_room(50) == -1 and game.next_corridor_room(54) == -1)
    game.notification(CanvasItem.NOTIFICATION_DRAW)
    print("PASS: continuous corridor coordinates, camera, velocity, branch boundaries and hero scale")
    game.queue_free()
    await process_frame
    quit()
