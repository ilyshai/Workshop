extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.campaign_started = true
    for boss in range(5):
        for skipped in [false, true]:
            game.earned_boss_rewards.clear()
            game.pending_boss = boss
            game.recovery_stage = 2
            game.begin_boss_cutscene(boss)
            assert(game.mode == "cutscene")
            if skipped:
                var key := InputEventKey.new()
                key.pressed = true
                key.keycode = KEY_ESCAPE
                game._input(key)
            else:
                for i in range(4): game.advance_boss_cutscene()
            assert(game.mode == "play")
            assert(game.recovery_stage == 0 and game.pending_boss == -1)
            assert(game.earned_boss_rewards == [boss])
            game.skip_boss_cutscene()
            assert(game.earned_boss_rewards == [boss])
            game.earned_boss_rewards.clear()
            game.load_game()
            assert(game.recovery_stage == 0 and game.pending_boss == -1)
            assert(game.earned_boss_rewards == [boss])
    print("PASS: five boss scenes: normal completion, skip, single reward, save/reload")
    game.queue_free()
    await process_frame
    quit()
