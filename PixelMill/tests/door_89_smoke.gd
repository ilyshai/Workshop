extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_physics_process(false)
    game.start_game(true)
    var scene = game.cinematics
    var stage = scene.opening_stage
    assert(stage.door_progress(10.7) == 0.0)
    var prev := 0.0
    for i in range(35):
        var v: float = stage.door_progress(10.95 + i * 0.1)
        assert(v >= prev and v <= 1.0)
        prev = v
    assert(stage.door_progress(13.7) >= 0.99)
    assert(stage.hero_x(16.0) > 339.0 and stage.hero_x(16.0) < stage.DOOR_HINGE)
    scene.player.seek(17.9, true)
    await create_timer(0.3).timeout
    assert(game.mode == "play" and game.room == 0)
    print("PASS: delayed door, smooth opening, actor enters aperture, first level transition")
    game.queue_free()
    await create_timer(0.5).timeout
    quit()
