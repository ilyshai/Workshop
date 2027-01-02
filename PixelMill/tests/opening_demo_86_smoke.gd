extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_physics_process(false)
    game.start_game(true)
    assert(game.mode == "opening_demo")
    assert(game.cinematics.DURATION == 18.0)
    var stage = game.cinematics.opening_stage
    var distinct := []
    for i in range(8):
        var pose: int = stage.pose_at((i + 0.01) / 12.0)
        if not distinct.has(pose): distinct.append(pose)
    assert(distinct.size() == 8)
    assert(stage.pose_at(5.7) == 10 and stage.pose_at(7.0) == 11)
    assert(stage.pose_at(10.5) == 13 and stage.pose_at(12.0) == 15)
    assert(stage.hero_x(3.0) > stage.hero_x(1.0) and stage.hero_x(16.0) > stage.hero_x(14.0))
    await create_timer(0.15).timeout
    assert(game.cinematics.timeline > 0.05)
    game.cinematics.toggle_pause()
    var t: float = game.cinematics.timeline
    await create_timer(0.15).timeout
    assert(absf(game.cinematics.timeline - t) < 0.01)
    game.cinematics.toggle_pause()
    game.cinematics.finish(true)
    assert(game.mode == "play" and game.opening_seen)
    var old_room: int = game.room
    game.mode = "story_menu"; game.choose_story(2)
    assert(game.mode == "opening_demo")
    game.cinematics.finish(true)
    assert(game.mode == "story_menu" and game.room == old_room)
    game.recovery_stage = 1; game.pending_boss = 0; assert(game.injury_index() == 0)
    game.pending_boss = 1; assert(game.injury_index() == 1)
    game.pending_boss = 2; assert(game.injury_index() == 2)
    game.recovery_stage = 0; assert(game.injury_index() == -1)
    print("PASS: 18s first scene, eight walk frames, reaction, door, pause, skip, replay, injury sprites")
    game.queue_free()
    await create_timer(0.5).timeout
    quit()
