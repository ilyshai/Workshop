extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    root.get_node("Localizer").overlay.hide()
    game.start_game(true)
    game.cinematics.player.pause()
    for frame in range(216):
        var t := (float(frame) + 0.01) / 12.0
        game.cinematics.player.seek(t, true)
        game.cinematics.opening_stage.time = t
        game.cinematics.opening_stage.queue_redraw()
        game.cinematics.queue_redraw()
        for i in range(3): await process_frame
        root.get_texture().get_image().save_png("/tmp/dw86-opening-frames/frame%03d.png" % frame)
        if frame % 48 == 0: print("CAPTURE ", frame)
    game.queue_free()
    await create_timer(0.5).timeout
    quit()
