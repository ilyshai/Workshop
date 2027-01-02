extends SceneTree
func _initialize() -> void: call_deferred("run")
func key(code: Key, pressed: bool) -> void:
    var e := InputEventKey.new(); e.keycode = code; e.pressed = pressed
    Input.parse_input_event(e)
func run() -> void:
    Engine.max_fps = 60
    var g = load("res://main.tscn").instantiate()
    root.add_child(g); await process_frame
    root.get_node("Localizer").overlay.hide()
    g.start_game(true); g.cinematics.finish(true)
    g.hero = Vector2(280, g.FLOOR); g.camera_x = 480; g.vel = Vector2.ZERO
    g.enemy_stagger = 20.0
    var landed_on_ledge := false
    var peak: float = g.FLOOR
    for tick in range(180):
        if tick == 12: key(KEY_SPACE, true)
        if tick == 17: key(KEY_SPACE, false)
        if tick == 85: key(KEY_D, true)
        if tick == 155: key(KEY_D, false)
        await physics_frame
        g.enemy_stagger = 20.0
        g.health = g.max_health()
        peak = minf(peak, g.hero.y)
        if tick > 25 and absf(g.hero.y - 258.0) < 1.0 and absf(g.vel.y) < 0.1: landed_on_ledge = true
    print("LIVE jump_peak_y=", peak, " landed_platform=", landed_on_ledge, " final_position=", g.hero)
    assert(landed_on_ledge)
    g.queue_free(); await process_frame; quit()
