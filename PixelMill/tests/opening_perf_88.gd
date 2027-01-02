extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    Engine.max_fps = 60
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    root.get_node("Localizer").overlay.hide()
    game.start_game(true)
    var start := Time.get_ticks_msec()
    var count := 0
    while Time.get_ticks_msec() - start < 4000:
        await process_frame
        count += 1
    var fps := count * 1000.0 / float(Time.get_ticks_msec() - start)
    print("OPENING SOFTWARE FPS: %.1f" % fps)
    game.queue_free()
    await create_timer(0.5).timeout
    quit()
