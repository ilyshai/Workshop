extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var g = load("res://main.tscn").instantiate()
    root.add_child(g); await process_frame
    root.get_node("Localizer").overlay.hide()
    g.start_game(true); g.cinematics.finish(true)
    g.set_process(false); g.set_physics_process(false)
    g.mode = "play"; g.boss_active = false; g.enemy_alive = true
    g.hero = Vector2(360, g.FLOOR); g.camera_x = 480
    g.enemy_x = 575; g.enemy_direction = -1.0; g.enemy_state = "patrol"
    g.recovery_stage = 0; g.turrets.clear(); g.hazards.clear()
    for kind in [20, 21, 22, 23]:
        g.enemy_type = kind; g.enemy_hp = g.enemy_max_health(); g.elapsed = 0.0
        g.queue_redraw(); await process_frame; await process_frame
        root.get_texture().get_image().save_png("/workspace/DeadWorkshop_10_2_enemy_%d.png" % kind)
    g.queue_free(); await process_frame; quit()
