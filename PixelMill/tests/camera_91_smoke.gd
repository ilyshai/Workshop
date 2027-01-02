extends SceneTree
const Camera = preload("res://scripts/camera_director_91.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
    if OS.get_environment("DW_TEST_ISOLATED") != "1":
        push_error("Use DW_TEST_ISOLATED=1 with a separate XDG_DATA_HOME")
        quit(1)
        return
    var c = Camera.new()
    var x := 480.0
    for i in range(120): x = c.update(1.0 / 60, x, 850.0, 260.0, 384.0, 576.0)
    assert(x <= 576.0 and x >= 384.0)
    c.reset(); x = 480.0
    for i in range(240): x = c.update(1.0 / 60, x, 500.0, 0.0, -960.0, 1920.0)
    assert(absf(x - 500.0) < 0.1)
    var game = load("res://main.tscn").instantiate()
    root.add_child(game); await process_frame
    game.set_process(false); game.set_physics_process(false)
    game.start_game(true); game.cinematics.finish(true)
    game.enemy_alive = false; game.turrets.clear(); game.recovery_stage = 0
    game.hero = Vector2(961, game.FLOOR); game.camera_x = 900
    assert(game.move_corridor(1))
    assert(game.room == 1 and absf(game.hero.x - 1.0) < 0.01 and absf(game.camera_x + 60.0) < 0.01)
    print("PASS: camera bounds, neutral recentering and seamless room coordinate transfer")
    game.queue_free(); await create_timer(0.5).timeout; quit()
