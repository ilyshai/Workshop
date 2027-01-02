extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    root.get_node("Localizer").overlay.hide()
    game.start_game(true)
    for id in range(6):
        game.start_cinematic(id, true)
        game.cinematics.player.seek(game.cinematics.DURATIONS[id] * 0.55, true)
        game.cinematics.queue_redraw()
        for i in range(4): await process_frame
        root.get_texture().get_image().save_png("/tmp/dw86-scene%d.png" % id)
    game.queue_free()
    await process_frame
    quit()
