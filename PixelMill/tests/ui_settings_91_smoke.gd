extends SceneTree
const Options = preload("res://scripts/game_options_91.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
    if OS.get_environment("DW_TEST_ISOLATED") != "1":
        push_error("Use DW_TEST_ISOLATED=1 with a separate XDG_DATA_HOME")
        quit(1)
        return
    var path := ProjectSettings.globalize_path(Options.PATH)
    if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
    var game = load("res://main.tscn").instantiate()
    root.add_child(game); await process_frame
    game.set_process(false); game.set_physics_process(false)
    game.start_game(true); game.cinematics.finish(true)
    game.parry_cooldown = 1.0; game.dash_cooldown = 2.0
    game.attack_held = true; game.joystick_axis = 1.0
    game.set_game_paused(true)
    assert(game.paused and not game.attack_held and game.joystick_axis == 0.0)
    var old_elapsed: float = game.elapsed
    game._process(5.0); game._physics_process(5.0)
    assert(game.parry_cooldown == 1.0 and game.dash_cooldown == 2.0 and game.elapsed == old_elapsed)
    var key := InputEventKey.new(); key.pressed = true; key.keycode = KEY_J
    game._input(key); assert(not game.attack_held)
    game.pause_action(1)
    assert(game.mode == "settings" and game.paused)
    game.settings_action(0); game.settings_action(1); game.settings_action(2); game.settings_action(7)
    assert(game.options.quality == 2 and game.options.intensity == 0 and game.options.master == 0)
    var loaded = Options.new(); loaded.load_options()
    assert(loaded.quality == 2 and loaded.intensity == 0 and loaded.master == 0 and loaded.difficulty == 2)
    game.settings_back(); assert(game.mode == "play" and game.paused)
    game.set_game_paused(false); assert(not game.paused)
    game.health = 33; game.save_game()
    game.set_game_paused(true); game.pause_action(2)
    assert(game.mode == "menu" and not game.paused)
    game.health = 1; game.difficulty = 0; game.load_game(); assert(game.health == 33 and game.difficulty == 2)
    game.begin_boss_cutscene(0); game.cutscene_elapsed = 0.5
    game.request_story_advance(); assert(game.cutscene_step == 0 and game.cutscene_elapsed == 3.0)
    game.request_story_advance(); assert(game.cutscene_step == 1)
    print("PASS: pause freezes timers and input, settings persistence, pause return, campaign save")
    game.queue_free(); await create_timer(0.5).timeout; quit()
