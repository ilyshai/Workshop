extends SceneTree
func _initialize() -> void:
    call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.start_game(true)
    game.mode = "play"
    game.room = 4
    game.enter_room()
    game.enemy_alive = true
    game.turrets.clear()
    assert(not game.travel_branch())
    game.enemy_alive = false
    assert(game.travel_branch() and game.room == 50)
    assert(game.sector_index() == 0 and game.explored_sectors.has(50))
    game.enemy_alive = false
    game.turrets.clear()
    assert(game.travel_branch() and game.room == 4)
    game.room = 52
    game.enter_room()
    game.enemy_alive = false
    game.turrets.clear()
    assert(game.travel_back() and game.room == 51 and game.hero.x == 855.0)
    game.room = 74
    game.enter_room()
    assert(game.sector_index() == 4)
    game.save_game()
    game.room = 0
    game.load_game()
    assert(game.room == 74 and game.explored_sectors.has(50))
    var cells := {}
    for i in game.WORLD_ROOMS:
        var cell = game.room_map_cell(i)
        assert(not cells.has(cell), "Each room needs a unique map cell")
        cells[cell] = true
    print("PASS: branch travel, lock, return, zone mapping and save/load")
    game.queue_free()
    await process_frame
    quit()
