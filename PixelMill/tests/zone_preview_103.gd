extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var g = load("res://main.tscn").instantiate()
    root.add_child(g); await process_frame
    root.get_node("Localizer").overlay.hide()
    g.start_game(true); g.cinematics.finish(true)
    g.set_process(false); g.set_physics_process(false)
    for zone in range(5):
        g.room = zone * 10; g.defeated_rooms.clear(); g.enter_room()
        g.hero = Vector2(360, g.FLOOR); g.camera_x = 480
        g.enemy_x = 680; g.enemy_alive = true; g.enemy_state = "patrol"
        g.elapsed = 2.0; g.room_intro_time = 0.0; g.vision_time = 20.0 if zone == 2 else 0.0
        g.queue_redraw(); await process_frame; await process_frame
        root.get_texture().get_image().save_png("/workspace/DeadWorkshop_10_3_zone_%d.png" % zone)
    g.queue_free(); await process_frame; quit()
