extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.start_game(true)
    game.mode = "play"
    assert(game.WORLD_ROOMS == 100)
    var cells := {}
    for i in range(100):
        var cell = game.room_map_cell(i)
        assert(not cells.has(cell))
        cells[cell] = true
        assert(game.room_sector(i) >= 0 and game.room_sector(i) < 5)
    for sector in range(5):
        var old_end: int = 54 + 5 * sector
        var new_first: int = 75 + 5 * sector
        assert(game.next_corridor_room(old_end) == new_first)
        assert(game.previous_corridor_room(new_first) == old_end)
        assert(game.next_corridor_room(new_first + 4) == -1)
    game.room = 0
    game.enter_room()
    assert(game.platforms.size() == 3)
    assert(game.platforms[0].position.y > game.platforms[1].position.y)
    game.room = 75
    game.enter_room()
    game.save_game()
    game.room = 0
    game.load_game()
    assert(game.room == 75)
    print("PASS: 100 distinct map cells, extension connections, platforms, save")
    game.queue_free()
    await process_frame
    quit()
