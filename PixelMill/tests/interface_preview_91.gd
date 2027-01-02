extends SceneTree
func _initialize() -> void: call_deferred("run")
func capture(game: Node, target: String) -> void:
    game.queue_redraw()
    for i in range(4): await process_frame
    root.get_texture().get_image().save_png(target)
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game); await process_frame
    root.get_node("Localizer").overlay.hide()
    game.start_game(true); game.cinematics.finish(true)
    game.set_process(false); game.set_physics_process(false)
    game.mode = "settings"; game.settings_selection = 0
    await capture(game, "/tmp/dw91-settings.png")
    game.mode = "play"; game.set_game_paused(true)
    await capture(game, "/tmp/dw91-pause.png")
    game.set_game_paused(false); game.begin_boss_cutscene(0)
    game.cutscene_elapsed = 2.0
    await capture(game, "/tmp/dw91-dialogue.png")
    game.queue_free(); await create_timer(0.5).timeout; quit()
