extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    root.get_node("Localizer").overlay.hide()
    game.start_game(true)
    game.cinematics.player.pause()
    for t in [2.0, 7.0, 12.0, 15.0]:
        game.cinematics.player.seek(t, true)
        game.cinematics.opening_stage.time = t
        game.cinematics.opening_stage.queue_redraw()
        game.cinematics.queue_redraw()
        for i in range(5): await process_frame
        root.get_texture().get_image().save_png("/tmp/opening-%.0f.png" % t)
    game.queue_free()
    await create_timer(0.5).timeout
    quit()
