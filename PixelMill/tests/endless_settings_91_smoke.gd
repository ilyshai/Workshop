extends SceneTree
const Options = preload("res://scripts/game_options_91.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
    if OS.get_environment("DW_TEST_ISOLATED") != "1":
        push_error("Use DW_TEST_ISOLATED=1 with a separate XDG_DATA_HOME")
        quit(1)
        return
    var o = Options.new(); o.difficulty = 2; o.quality = 0; assert(o.save_options() == OK)
    var game = load("res://endless.tscn").instantiate()
    root.add_child(game); await process_frame
    game.set_process(false); game.set_physics_process(false)
    assert(game.difficulty == 2 and game.options.quality == 0)
    game.set_game_paused(true); game.pause_action(1)
    game.settings_action(7, -1); assert(game.difficulty == 1)
    game.settings_back(); assert(game.mode == "play" and game.paused)
    var check = Options.new(); check.load_options(); assert(check.difficulty == 1)
    print("PASS: endless difficulty and quality persist, settings return to paused game")
    game.queue_free(); await create_timer(0.5).timeout; quit()
