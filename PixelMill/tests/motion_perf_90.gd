extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    Engine.max_fps = 60
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    root.get_node("Localizer").overlay.hide()
    game.start_game(true); game.cinematics.finish(true)
    game.hazards.clear(); game.turrets.clear(); game.loot_items.clear()
    game.joystick_axis = 1.0
    var start := Time.get_ticks_msec()
    var frames := 0
    while Time.get_ticks_msec() - start < 4000:
        await process_frame
        frames += 1
    print("GAMEPLAY SOFTWARE FPS: %.1f" % (frames * 1000.0 / float(Time.get_ticks_msec() - start)))
    game.queue_free()
    await create_timer(0.5).timeout
    quit()
