extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var save_path := "user://deadworkshop_alpha_2_6_50_rooms.cfg"
    if FileAccess.file_exists(save_path): DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false); game.set_physics_process(false)
    game.mode = "menu"
    game.menu_pending = 0; game.menu_flash = 0.0; game._process(0.1)
    assert(game.mode == "story_menu")
    game.save_game() # Settings alone do not create campaign progress.
    game.choose_story(1)
    assert(game.mode == "story_menu")
    game.choose_story(0)
    assert(game.mode == "loading" and game.loading_new_game)
    game._process(1.2)
    assert(game.mode == "play" and game.room == 0 and FileAccess.file_exists(save_path))
    game.room = 6; game.health = 40; game.save_game()
    game.room = 1; game.health = 100
    game.mode = "story_menu"; game.choose_story(1)
    assert(game.mode == "loading" and not game.loading_new_game)
    game._process(1.2)
    assert(game.mode == "play" and game.room == 6 and game.health == 40)
    game.mode = "story_menu"; game.choose_story(2); assert(game.mode == "menu")
    print("PASS: story menu, missing save, new game, saved progress, back")
    game.queue_free()
    await process_frame
    quit()
