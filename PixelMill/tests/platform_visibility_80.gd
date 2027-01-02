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
    game.room_intro_time = 0.0
    game.hazards.clear()
    game.loot_items.clear()
    game.camera_shake_enabled = false
    game.enemy_type = 1
    game.enemy_x = 260
    game.enemy_direction = -1
    game.enemy_alive = true
    game.queue_redraw()
    for i in range(5): await process_frame
    var with_enemy := root.get_texture().get_image()
    with_enemy.save_png("/tmp/dw80-platform-enemy.png")
    game.enemy_alive = false
    game.queue_redraw()
    for i in range(5): await process_frame
    var clear := root.get_texture().get_image()
    clear.save_png("/tmp/dw80-platform-clear.png")
    # Interior of the first platform, within the enemy silhouette.
    var pixel := Vector2i(320, 240)
    assert(with_enemy.get_pixelv(pixel).is_equal_approx(clear.get_pixelv(pixel)), "Platform edge must stay visible over an enemy")
    print("PASS: platform pixel unchanged when an enemy overlaps it")
    game.queue_free()
    quit()
