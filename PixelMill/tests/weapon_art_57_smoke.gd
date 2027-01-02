extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var g = load("res://main.tscn").instantiate()
    root.add_child(g)
    await process_frame
    g.set_process(false)
    g.set_physics_process(false)
    g.start_game(true)
    assert(g.hammer_poses.get_width() == 2172 and g.hammer_poses.get_height() == 724)
    assert(g.spear_poses.get_width() == 2172 and g.spear_poses.get_height() == 724)
    for weapon in [1, 3]:
        g.weapon_index = weapon
        for phase in [0.1, 0.45, 0.8]:
            g.attack_duration = 0.4
            g.attack_time = 0.4 * (1.0 - phase)
            for upgrade in [0, 5]:
                g.upgrades = upgrade
                g.notification(CanvasItem.NOTIFICATION_DRAW)
        g.block_held = true
        g.notification(CanvasItem.NOTIFICATION_DRAW)
        g.block_held = false
    print("PASS: hammer and spear atlases, attack phases, implant stages and block draw")
    g.queue_free()
    await process_frame
    quit()
