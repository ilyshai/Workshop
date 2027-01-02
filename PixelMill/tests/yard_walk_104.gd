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
    g.hero = Vector2(350, g.FLOOR); g.camera_x = 384
    g.enemy_stagger = 30.0
    var smallest := 9999.0
    var largest := -9999.0
    var reached_right := false
    for tick in range(210):
        if tick == 10: key(KEY_D, true)
        if tick == 100:
            key(KEY_D, false); key(KEY_A, true); reached_right = true
        if tick == 190: key(KEY_A, false)
        await physics_frame
        g.enemy_stagger = 30.0
        g.health = g.max_health()
        smallest = minf(smallest, g.camera_x)
        largest = maxf(largest, g.camera_x)
    print("CAMERA range=", smallest, "..", largest, " returned_left=", reached_right and g.camera_x < largest - 25)
    assert(largest - smallest > 60.0 and g.camera_x < largest - 25.0)
    g.queue_free(); await process_frame; quit()
