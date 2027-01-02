extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.sound_pool.clear()
    for danger in ["trap", "mine", "wave", "arena"]:
        game.start_game(true)
        game.room = 9
        game.enter_room()
        game.boss_arena.enabled = danger == "arena"
        game.health = 20
        game.invulnerable = 0
        game.hero = Vector2(480, game.FLOOR)
        var prior: int = game.room_revision
        if danger == "trap":
            game.boss_traps.append(Vector2(100, 3))
            game.boss_traps.append(Vector2(480, 3))
        elif danger == "mine":
            game.boss_mines.append(Vector2(100, 0.01))
            game.boss_mines.append(Vector2(480, 0.01))
        elif danger == "wave":
            game.boss_shockwaves.append(Vector2(100, 0))
            game.boss_shockwaves.append(Vector2(480, 0))
        else:
            game.boss_arena.update(game, 5.9)
            game.boss_arena.update(game, 1.4)
        if danger != "arena": game.update_guardian(0.016)
        assert(game.room_revision > prior and game.health == 100, "Death should restart room safely: " + danger)
        assert(game.boss_traps.is_empty() and game.boss_mines.is_empty() and game.boss_shockwaves.is_empty())
        game.update_guardian(0.016)
        assert(game.mode == "play" and game.enemy_alive)
    # A parry may defeat the boss while its trap array is being processed.
    game.start_game(true)
    game.room = 9
    game.enter_room()
    game.boss_arena.enabled = false
    game.hero = Vector2(480, game.FLOOR)
    game.enemy_x = 480
    game.enemy_hp = 1
    game.parry_window = 0.2
    game.boss_traps.append(Vector2(100, 3))
    game.boss_traps.append(Vector2(480, 3))
    game.update_guardian(0.016)
    assert(game.mode == "cutscene" and not game.enemy_alive)
    assert(game.boss_traps.is_empty())
    print("PASS: lethal trap, mine, wave and arena hazard restart boss; parry victory clears arrays safely")
    game.queue_free()
    await process_frame
    quit()
