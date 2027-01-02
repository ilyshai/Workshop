extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.start_game(true)
    game.room = 20
    game.enter_room()
    assert(game.sector_index() == 2)
    assert(game.NAMES[2] == "Лаборатория")
    var crop: Rect2 = game.Backdrops.source_rect(2, 20)
    assert(crop.position.x >= 0 and crop.end.x <= game.Backdrops.LAB.get_width())
    assert(crop.end.y <= game.Backdrops.LAB.get_height())
    game.mode = "play"
    game.notification(CanvasItem.NOTIFICATION_DRAW)
    print("PASS: laboratory name, zone mapping, texture bounds and rendering")
    game.queue_free()
    await process_frame
    quit()
