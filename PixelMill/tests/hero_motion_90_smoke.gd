extends SceneTree
const Motion = preload("res://scripts/hero_motion_state.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var state = Motion.new()
    state.advance(0.016, 2.0, 125.0, 1, true, false)
    assert(state.current == Motion.State.START_WALK)
    for i in range(10): state.advance(0.016, 2.0, 125.0, 1, true, false)
    assert(state.current == Motion.State.WALK)
    state.advance(0.016, 2.0, -125.0, -1, true, false)
    assert(state.current == Motion.State.TURN)
    for i in range(12): state.advance(0.016, 0.0, 0.0, -1, true, false)
    for i in range(12): state.advance(0.016, 0.0, 0.0, -1, true, false)
    assert(state.current == Motion.State.IDLE)
    state.interact(); state.advance(0.016, 0.0, 0.0, -1, true, false)
    assert(state.current == Motion.State.INTERACT)
    state.advance(0.016, 0.0, 0.0, -1, false, false)
    assert(state.current == Motion.State.AIR)
    state.advance(0.016, 0.0, 0.0, -1, true, true)
    assert(state.current == Motion.State.ACTION)
    var distances: Array[float] = []
    for hz in [30, 60, 120]:
        var s = Motion.new()
        for i in range(hz): s.advance(1.0 / hz, 240.0 / hz, 240.0, 1, true, false)
        distances.append(s.distance)
    assert(absf(distances[0] - distances[2]) < 0.01)
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false); game.set_physics_process(false)
    game.start_game(true); game.cinematics.finish(true)
    game.hazards.clear(); game.turrets.clear(); game.loot_items.clear()
    game.hero = Vector2(25.0, game.FLOOR); game.vel = Vector2.ZERO
    game.joystick_axis = -1.0
    var before: float = game.hero_step
    for i in range(20): game._physics_process(1.0 / 60.0)
    assert(absf(game.hero_step - before) < 0.001)
    game.joystick_axis = 1.0
    for i in range(30): game._physics_process(1.0 / 60.0)
    assert(game.hero.x > 25.0 and game.facing == 1 and game.hero_step > before)
    game.joystick_axis = -1.0
    for i in range(15): game._physics_process(1.0 / 60.0)
    assert(game.facing == -1)
    game.joystick_axis = 0.0
    for i in range(30): game._physics_process(1.0 / 60.0)
    assert(absf(game.vel.x) < 0.01 and game.hero_motion.current == Motion.State.IDLE)
    print("PASS: gait states, reversal, stop, interaction, distance/FPS invariance and no wall-step drift")
    game.queue_free()
    await create_timer(0.5).timeout
    quit()
