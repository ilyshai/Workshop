extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    root.get_node("Localizer").overlay.hide()
    game.start_game(true)
    game.set_process(false)
    game.set_physics_process(false)
    game.enemy_type = 5
    game.enemy_x = 570
    game.hero.x = 390
    game.queue_redraw()
    for i in range(5): await process_frame
    root.get_texture().get_image().save_png("/tmp/dw73-enemy.png")
    game.room = 9
    game.boss_active = true
    game.enemy_x = 590
    game.queue_redraw()
    for i in range(5): await process_frame
    root.get_texture().get_image().save_png("/tmp/dw73-boss.png")
    quit()
