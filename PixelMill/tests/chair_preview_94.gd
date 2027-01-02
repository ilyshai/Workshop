extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    root.get_node("Localizer").overlay.hide()
    game.set_process(false)
    game.set_physics_process(false)
    game.mode = "cutscene"
    game.cutscene_boss = 1
    game.cutscene_step = 2
    game.upgrades = 1
    for i in range(66):
        game.cutscene_elapsed = float(i) / 12.0
        game.queue_redraw()
        await process_frame
        await process_frame
        root.get_texture().get_image().save_png("/tmp/dw94frames/%03d.png" % i)
    game.queue_free()
    await process_frame
    quit()
