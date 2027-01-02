extends SceneTree
func _initialize() -> void:
    call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.start_game(true)
    game.cinematics.finish(true)
    game.room = game.BOSS_ROOMS[0]
    game.pending_boss = 0
    game.recovery_stage = 2
    game.enemy_alive = false
    game.hero.x = game.STATION_X
    game.hero.y = game.FLOOR
    assert(game.experimental_chair != null)
    assert(game.story_interaction_available())
    assert(game.interact_story())
    assert(game.mode == "cutscene")
    for i in range(4):
        game.advance_boss_cutscene()
    assert(game.recovery_stage == 0 and game.earned_boss_rewards.has(0))
    print("PASS: chair story interaction and implant completion")
    game.queue_free()
    await process_frame
    quit()
