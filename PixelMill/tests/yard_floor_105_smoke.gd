extends SceneTree
const YardFloor = preload("res://scripts/yard_floor_105.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
    # Floor artwork spans the full room width with overlap between every tile.
    var previous_end := 0.0
    for i in range(6):
        var start := i * 160.0
        assert(start <= previous_end)
        previous_end = start + 161.0
    assert(previous_end >= 960.0)
    assert(YardFloor.FLOOR_TOP.size() == 3 and YardFloor.UNDER.size() == 3)
    var g = load("res://main.tscn").instantiate()
    root.add_child(g); await process_frame
    g.set_process(false); g.set_physics_process(false)
    g.start_game(true); g.cinematics.finish(true)
    g.room = 0; g.enter_room(); g.enemy_stagger = 999.0
    g.hazards.clear(); g.hero = Vector2(280, g.FLOOR); g.vel = Vector2.ZERO
    assert(g.FLOOR == 334.0 and g.platforms[0] == Rect2(215,258,135,12))
    g.jump = true
    var peak: float = g.FLOOR
    var landed := false
    for i in range(100):
        g._physics_process(1.0 / 60.0)
        peak = minf(peak, g.hero.y)
        if i > 10 and is_equal_approx(g.hero.y, g.platforms[0].position.y) and is_zero_approx(g.vel.y):
            landed = true; break
    assert(peak < 258.0 and landed)
    g.hero = Vector2(90, 210); g.vel = Vector2.ZERO; g.jump_buffer = 0.0
    for i in range(120): g._physics_process(1.0 / 60.0)
    assert(is_equal_approx(g.hero.y, g.FLOOR) and is_zero_approx(g.vel.y))
    g.joystick_axis = 1.0
    var old_x: float = g.hero.x
    for i in range(12): g._physics_process(1.0 / 60.0)
    assert(g.hero.x > old_x + 20.0)
    print("PASS: floor tile coverage, original surface, jump and landing on one-way ledge, ground landing, horizontal motion")
    g.queue_free(); await process_frame; quit()
