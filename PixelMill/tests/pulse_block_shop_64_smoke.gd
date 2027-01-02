extends SceneTree
func _initialize() -> void: call_deferred("run")
func touch(game: Node, id: int, pressed: bool) -> void:
    var event := InputEventScreenTouch.new()
    event.index = id
    event.pressed = pressed
    event.position = game.SKILL_SHIELD * game.get_viewport_rect().size / Vector2(game.W, game.H)
    game._input(event)
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.sound_pool.clear()
    game.start_game(true)
    game.upgrades = 1
    game.enemy_alive = true
    game.enemy_x = game.hero.x + 100
    game.enemy_hp = 20
    game.turrets.clear()
    touch(game, 4, true)
    assert(game.pulse_held and game.enemy_hp == 20)
    game.notification(CanvasItem.NOTIFICATION_DRAW)
    touch(game, 5, false)
    assert(game.pulse_held and game.enemy_hp == 20)
    touch(game, 4, false)
    assert(not game.pulse_held and game.enemy_hp == 18)
    assert(game.pulse_cooldown > 0)
    assert(game.pulse_hits_point(game.hero + Vector2(205, -48)))
    assert(not game.pulse_hits_point(game.hero + Vector2(206, -48)))
    game.pulse_cooldown = 0
    var key := InputEventKey.new()
    key.keycode = KEY_Q
    key.pressed = true
    game._input(key)
    assert(game.pulse_held)
    key.pressed = false
    game._input(key)
    assert(not game.pulse_held and game.enemy_hp == 16)
    for weapon in [-1, 0, 1, 2, 4]:
        game.weapon_index = weapon
        game.block_held = true
        game.parry_window = 0
        var health_before: int = game.health
        game.apply_damage(game.hero.x + 40)
        assert(game.health == health_before)
        assert(game.block_pose_for_weapon(weapon) in [3, 4])
        game.notification(CanvasItem.NOTIFICATION_DRAW)
    var shop = load("res://scripts/shop.gd").new()
    for i in range(3):
        var row := Rect2(75, 153 + i * 74, 798, 66)
        var button: Rect2 = shop.BUY_RECTS[i]
        assert(row.encloses(button))
        assert(absf(row.get_center().y - button.get_center().y) <= 1)
    shop.free()
    game.queue_free()
    await process_frame
    print("PASS: pulse hold/release, range, keyboard and touch, weapon guards, shop alignment")
    quit()
