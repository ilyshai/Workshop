extends SceneTree
func _initialize() -> void:
    call_deferred("run")
func run() -> void:
    var old := ConfigFile.new()
    old.set_value("progress", "room", 39)
    old.set_value("progress", "health", 3)
    old.set_value("progress", "upgrades", 4)
    assert(old.save("user://deadworkshop_alpha_2_6_50_rooms.cfg") == OK)
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    assert(game.health == 60 and game.max_health() == 125)
    game.save_game()
    game.health = 1
    game.load_game()
    assert(game.health == 60 and game.upgrades == 4)
    print("PASS: legacy five-point health migrated and new save reloaded")
    game.queue_free()
    await process_frame
    quit()
