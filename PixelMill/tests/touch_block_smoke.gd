extends SceneTree
func _initialize() -> void: call_deferred("run")
func screen(game: Node, point: Vector2) -> Vector2:
    return point * game.get_viewport_rect().size / Vector2(game.W, game.H)
func touch(game: Node, index: int, point: Vector2, pressed: bool) -> void:
    var e := InputEventScreenTouch.new()
    e.index = index
    e.pressed = pressed
    e.position = screen(game, point)
    game._input(e)
func drag(game: Node, index: int, point: Vector2) -> void:
    var e := InputEventScreenDrag.new()
    e.index = index
    e.position = screen(game, point)
    game._input(e)
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.sound_pool.clear()
    game.start_game(true)
    touch(game, 1, game.PAD_CENTER, true)
    assert(game.joystick_axis == 0.0)
    drag(game, 1, game.PAD_CENTER + Vector2(60, 0))
    assert(game.joystick_axis > 0.95)
    touch(game, 2, game.QUICK_PARRY, true)
    assert(game.block_held and game.joystick_axis > 0.95)
    game.parry_window = 0
    game.apply_damage(700)
    assert(game.health == 100, "Held block prevents damage")
    game.perform_octagon_attack()
    assert(game.attack_time == 0, "Cannot attack while blocking")
    game.notification(CanvasItem.NOTIFICATION_DRAW)
    touch(game, 2, game.QUICK_PARRY, false)
    assert(not game.block_held and game.joystick_axis > 0.95)
    game.invulnerable = 0
    game.apply_damage(700)
    assert(game.health == 80, "Released block permits damage")
    drag(game, 1, game.PAD_CENTER - Vector2(60, 0))
    assert(game.joystick_axis < -0.95)
    touch(game, 1, game.PAD_CENTER, false)
    assert(game.joystick_axis == 0 and game.joystick_touch_index == -1)
    print("PASS: analog joystick drag and release, multitouch block, block protection, weapon lock")
    game.queue_free()
    await process_frame
    quit()
