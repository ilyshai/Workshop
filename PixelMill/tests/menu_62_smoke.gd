extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var g = load("res://main.tscn").instantiate()
    root.add_child(g)
    await process_frame
    g.set_process(false)
    g.set_physics_process(false)
    assert(g.menu_buttons.size() == 5)
    g.mode = "menu"
    g.menu_pending = 0
    g.menu_flash = 0
    g._process(0.01)
    assert(g.mode == "loading")
    g._process(1.2)
    assert(g.mode == "play" and g.health <= g.max_health())
    print("PASS: five menu buttons and story entry")
    g.queue_free()
    await process_frame
    quit()
