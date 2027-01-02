extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    root.get_node("Localizer").overlay.hide()
    game.start_game(true)
    game.cinematics.finish(true)
    game.set_process(false)
    game.set_physics_process(false)
    game.mode = "play"
    game.hero = Vector2(400, game.FLOOR)
    game.camera_x = 400
    game.weapon_index = 2
    game.attack_weapon_index = 2
    game.facing = 1
    game.attack_facing = 1
    game.attack_duration = 0.07666667
    game.enemy_alive = true
    game.enemy_x = 470
    game.enemy_hp = 100
    game.boss_active = false
    game.recovery_stage = 0
    for i in range(45):
        game.combo_step = int(i / 15)
        game.fist_combo_step = game.combo_step
        var progress := float(i % 15) / 15.0
        game.attack_time = game.attack_duration * (1.0 - progress)
        game.elapsed = float(i) / 25.0
        game.queue_redraw()
        await process_frame
        await process_frame
        root.get_texture().get_image().save_png("/tmp/dw100frames/%03d.png" % i)
    game.queue_free()
    await process_frame
    quit()
