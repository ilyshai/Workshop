extends SceneTree
const Profile = preload("res://scripts/endless_profile.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var old := ConfigFile.new()
    old.set_value("profile", "bolts", 300)
    old.set_value("upgrades", "health", 2)
    assert(old.save(Profile.PATH) == OK)
    var initial := Profile.load_profile()
    assert(initial.health == 2 and initial.bolts == 300)
    assert(not Profile.owns_weapon(initial, 0) and Profile.owns_weapon(initial, -1))
    var shop = load("res://shop.tscn").instantiate()
    root.add_child(shop)
    await process_frame
    for i in range(4):
        var tap := InputEventScreenTouch.new()
        tap.index = i
        tap.pressed = true
        tap.position = shop.weapon_card(i).get_center() * shop.get_viewport_rect().size / Vector2(960, 540)
        shop._input(tap)
    assert(Profile.load_profile().bolts == 260)
    for i in range(4): assert(bool(Profile.load_profile().get("weapon_" + Profile.WEAPON_KEYS[i], false)))
    assert(not shop.try_weapon(0) and Profile.load_profile().bolts == 260)
    shop.tab = 1
    for i in range(5):
        var tap := InputEventScreenTouch.new()
        tap.index = i
        tap.pressed = true
        tap.position = shop.row_button(i).get_center() * shop.get_viewport_rect().size / Vector2(960, 540)
        shop._input(tap)
    var saved := Profile.load_profile()
    assert(saved.bolts == 235 and saved.health == 2)
    for key in Profile.IMPLANT_KEYS: assert(saved["implant_" + key] == 1)
    for mode in range(4):
        shop.tab = mode
        shop.notification(CanvasItem.NOTIFICATION_DRAW)
    var game = load("res://endless.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.sound_pool.clear()
    game.start_endless()
    game.cycle_weapon()
    assert(game.weapon_index == 0)
    game.pulse_cooldown = 0
    game.use_pulse()
    assert(is_equal_approx(game.pulse_cooldown, 4.0))
    game.vision_time = 0
    game.vision_cooldown = 0
    game.use_vision()
    assert(is_equal_approx(game.vision_time, 35.0))
    game.dash_cooldown = 0
    game.use_dash()
    assert(is_equal_approx(game.dash_cooldown, 0.9))
    assert(game.implant_level("arm") == 1 and game.implant_level("neck") == 1)
    shop.queue_free()
    game.queue_free()
    print("PASS: old saves, shop taps, locked weapons, implant purchases and effects")
    quit()
