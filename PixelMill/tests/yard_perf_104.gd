extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    Engine.max_fps = 0
    var g = load("res://main.tscn").instantiate()
    root.add_child(g); await process_frame
    root.get_node("Localizer").overlay.hide()
    g.start_game(true); g.cinematics.finish(true)
    g.set_process(false); g.set_physics_process(false)
    var times: Array[float] = []
    for zone in range(1):
        g.room = zone * 10; g.defeated_rooms.clear(); g.enter_room()
        g.hero = Vector2(360, g.FLOOR); g.camera_x = 480
        g.elapsed = 2.0; g.vision_time = 20.0
        for i in range(205):
            var start := Time.get_ticks_usec()
            g.queue_redraw()
            await RenderingServer.frame_post_draw
            if i >= 5: times.append((Time.get_ticks_usec() - start) / 1000.0)
    times.sort()
    print("RENDER SAMPLE frames=", times.size(), " median_ms=", times[times.size() / 2], " p95_ms=", times[int(times.size() * 0.95)])
    g.queue_free(); await process_frame; quit()
