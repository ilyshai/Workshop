extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_physics_process(false)
    game.start_game(true)
    assert(game.mode == "cinematic" and game.cinematics.scene_id == 0)
    await create_timer(0.15).timeout
    assert(game.cinematics.timeline > 0.05)
    game.cinematics.toggle_pause()
    var paused_at: float = game.cinematics.timeline
    await create_timer(0.15).timeout
    assert(absf(game.cinematics.timeline - paused_at) < 0.01)
    game.cinematics.toggle_pause()
    game.cinematics.finish(true)
    assert(game.mode == "play" and game.watched_scenes.has(0))
    for i in range(4):
        game.room = game.BOSS_ROOMS[i]
        game.enter_room(); game.enemy_hp = 1
        game.damage_enemy(2)
        assert(game.recovery_stage == 1 and game.injury_index() == (i if i < 3 else -1))
        game.hero = Vector2(game.recovery_x, game.FLOOR)
        assert(game.interact_story())
        game.hero = Vector2(game.STATION_X, game.FLOOR)
        assert(game.interact_story())
        assert(game.mode == "cinematic" and game.cinematics.scene_id == i + 1)
        game.cinematics.finish(true)
        assert(game.mode == "play" and game.earned_boss_rewards.has(i) and game.recovery_stage == 0)
        assert(game.watched_scenes.has(i + 1))
        if i == 3: assert(game.room == game.BOSS_ROOMS[4])
    game.start_cinematic(5)
    game.cinematics.finish(true)
    assert(game.mode == "story_menu" and game.watched_scenes.size() == 6)
    var rewards: Array = game.earned_boss_rewards.duplicate()
    var saved_room: int = game.room
    game.mode = "replay_menu"; game.choose_replay(2)
    assert(game.mode == "cinematic")
    game.cinematics.finish(true)
    assert(game.mode == "replay_menu" and game.room == saved_room and game.earned_boss_rewards == rewards)
    game.save_game(); game.watched_scenes.clear(); game.load_game()
    assert(game.watched_scenes.size() == 6)
    print("PASS: six cinematics, animation clock, pause, skip, boss upgrades, injuries, replay and saved history")
    game.queue_free()
    await process_frame
    await create_timer(0.5).timeout
    quit()
