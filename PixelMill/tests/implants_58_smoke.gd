extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var g = load("res://main.tscn").instantiate()
    root.add_child(g)
    await process_frame
    g.set_process(false)
    g.set_physics_process(false)
    g.start_game(true)
    assert(g.weapon_pose_atlas(0) == g.blade_implant_poses)
    assert(g.weapon_pose_atlas(1) == g.hammer_poses)
    assert(g.weapon_pose_atlas(2) == g.fists_implant_poses)
    assert(g.weapon_pose_atlas(3) == g.spear_poses)
    assert(g.weapon_pose_atlas(4) == g.disc_launcher_poses)
    for id in range(5):
        var atlas: Texture2D = g.weapon_pose_atlas(id)
        assert(atlas.get_width() == 2172 and atlas.get_height() == 724)
        g.weapon_index = id
        for phase in [0.1, 0.45, 0.8]:
            g.attack_duration = 0.4
            g.attack_time = 0.4 * (1.0 - phase)
            for upgrade in [0, 5]:
                g.upgrades = upgrade
                g.notification(CanvasItem.NOTIFICATION_DRAW)
        g.block_held = true
        g.notification(CanvasItem.NOTIFICATION_DRAW)
        g.block_held = false
    print("PASS: five weapon atlases, sprite dimensions, attack phases, implant stages and block")
    g.queue_free()
    await process_frame
    quit()
