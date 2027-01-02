extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false); game.set_physics_process(false)
    game.start_game(true)
    assert(game.mode == "prologue")
    for i in range(4): game.advance_prologue()
    assert(game.mode == "play")
    for idx in range(3):
        game.room = game.BOSS_ROOMS[idx]
        game.enter_room()
        game.enemy_hp = 1
        game.damage_enemy(2)
        assert(game.mode == "play" and game.recovery_stage == 1 and not game.earned_boss_rewards.has(idx))
        assert(not game.move_corridor(1))
        game.hero.x = game.recovery_x
        assert(game.interact_story() and game.recovery_stage == 2)
        game.save_game()
        game.recovery_stage = 0; game.pending_boss = -1
        game.load_game(); game.enter_room()
        assert(game.recovery_stage == 2 and game.pending_boss == idx and not game.enemy_alive)
        game.hero.x = game.STATION_X
        assert(game.interact_story() and game.mode == "cutscene")
        for i in range(4): game.advance_boss_cutscene()
        assert(game.mode == "play" and game.recovery_stage == 0 and game.earned_boss_rewards.has(idx))
        assert(game.has_implant(game.STORY_KEYS[idx], idx + 1))
    assert(game.has_implant("arm", 4) and game.has_implant("back", 1) and game.has_implant("legs", 3))
    assert(not game.has_implant("eyes", 2))
    print("PASS: prologue, search, station, gated exit, save/resume, arms/back/legs")
    game.queue_free()
    await process_frame
    quit()
