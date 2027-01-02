extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    if OS.get_environment("DW_TEST_ISOLATED") != "1":
        push_error("Use DW_TEST_ISOLATED=1 with a separate XDG_DATA_HOME")
        quit(1)
        return
    var game = load("res://main.tscn").instantiate()
    root.add_child(game); await process_frame
    root.get_node("Localizer").overlay.hide()
    game.options.fullscreen = false; game.options.resolution = 1; game.options.apply_window()
    for i in range(5): await process_frame
    assert(DisplayServer.window_get_size() == Vector2i(1280, 720))
    for i in range(12):
        var r: Rect2 = game.settings_rect(i)
        assert(r.position.x >= 0 and r.position.y >= 0 and r.end.x <= game.W and r.end.y <= game.H)
        for j in range(i): assert(not r.intersects(game.settings_rect(j)))
    for r in game.PAUSE_BUTTONS:
        assert(r.position.x >= 0 and r.position.y >= 0 and r.end.x <= game.W and r.end.y <= game.H)
    DisplayServer.window_set_size(Vector2i(1024, 768))
    for i in range(5): await process_frame
    assert(DisplayServer.window_get_size() == Vector2i(1024, 768))
    print("PASS: 1280x720 and 1024x768 windows; menu controls fit and do not overlap")
    game.queue_free(); await create_timer(0.5).timeout; quit()
