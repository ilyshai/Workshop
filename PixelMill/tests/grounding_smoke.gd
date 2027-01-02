extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.sound_pool.clear()
    game.start_game(true)
    for boss in [false, true]:
        var texture: Texture2D = game.boss_combat_atlas if boss else game.enemy_combat_atlas
        var feet: Array = game.CombatVisuals.BOSS_FEET if boss else game.CombatVisuals.ENEMY_FEET
        assert(texture.get_width() == 1122 and texture.get_height() == 1402)
        var img := texture.get_image()
        for kind in range(5):
            for frame in range(4):
                var x0 := int(round(float(frame) * img.get_width() / 4))
                var x1 := int(round(float(frame + 1) * img.get_width() / 4))
                var y0 := int(round(float(kind) * img.get_height() / 5))
                var baseline: int = feet[kind][frame]
                var opaque := 0
                for x in range(x0, x1):
                    if img.get_pixel(x, y0 + baseline - 1).a > 0.5: opaque += 1
                assert(opaque >= 4, "Frame bottom must meet visible artwork")
                # The renderer clips each cell at this baseline and anchors it at FLOOR.
                assert(baseline > 0 and baseline <= 281)
    game.boss_active = true
    game.notification(CanvasItem.NOTIFICATION_DRAW)
    print("PASS: visible baseline in all 40 ordinary-enemy and boss frames")
    game.queue_free()
    await process_frame
    quit()
