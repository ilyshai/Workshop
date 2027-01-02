extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false); game.set_physics_process(false)
    game.start_game(true)
    game.mode = "play"; game.health = 100; game.hero = Vector2(300, game.FLOOR)
    var s = game.factory_specials
    s.reset()
    var spider = {"type":10, "x":500.0, "windup":0.01, "facing":-1.0}
    s.update_robot(game, spider, 0.02)
    assert(s.shots.size() == 1)
    var frog = {"type":13, "x":500.0, "windup":0.01, "facing":-1.0}
    s.update_robot(game, frog, 0.02)
    assert(float(frog["lunge"]) > 0)
    var roller = {"type":17, "x":500.0, "windup":0.01, "facing":-1.0}
    s.update_robot(game, roller, 0.02)
    assert(float(roller["lunge"]) > 0)
    var mantis = {"type":15, "x":350.0, "windup":0.01, "facing":-1.0}
    s.update_robot(game, mantis, 0.02)
    assert(int(mantis["combo_left"]) == 3)
    var crane = {"type":16, "x":350.0, "windup":0.01, "facing":-1.0}
    s.update_robot(game, crane, 0.02)
    assert(s.player_restrained())
    game.attack_time = 0.0; game.perform_octagon_attack(); assert(game.attack_time == 0.0)
    s.block_pressed(game); assert(not s.player_restrained())
    var press = {"type":9, "x":600.0, "facing":-1.0}
    s.update_robot(game, press, 7.5)
    assert(s.press_inset() > 170.0)
    s.remove_robot(press); assert(s.press_inset() == 0.0)
    var deaths: int = game.deaths
    s.update_robot(game, press, 7.6)
    assert(game.deaths == deaths + 1)
    print("PASS: energy spider, frog, roller, mantis combo, crane escape, press release and lethal timer")
    game.queue_free()
    await process_frame
    quit()
