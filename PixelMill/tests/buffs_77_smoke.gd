extends SceneTree
const Profile = preload("res://scripts/endless_profile.gd")
const SAVE := "user://deadworkshop_alpha_2_6_50_rooms.cfg"
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var old := ConfigFile.new()
    old.set_value("progress", "room", 0)
    old.set_value("progress", "health", 50)
    old.set_value("progress", "health_scale", 100)
    old.set_value("progress", "energy", 100.0)
    old.set_value("progress", "upgrades", 0)
    assert(old.save(SAVE) == OK)
    var profile := Profile.load_profile()
    profile.bolts = 1000000
    assert(Profile.save_profile(profile) == OK)
    var shop = load("res://shop.tscn").instantiate()
    root.add_child(shop)
    await process_frame
    for key in Profile.IMPLANT_KEYS:
        for level in range(3): assert(shop.try_upgrade("implant_" + key))
    shop.queue_free()
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.sound_pool.clear()
    assert(game.implant_level("eyes") == 3)
    assert(game.health == 125 and game.max_health() == 125)
    assert(game.energy == 250.0 and game.max_energy() == 250.0)
    game.start_game(false)
    assert(game.has_implant("back", 1) and game.has_implant("legs", 3) and game.has_implant("eyes", 2))
    assert(is_equal_approx(game.pulse_radius(), 266.5) and game.pulse_damage() == 4)
    game.current_critical = false
    assert(is_equal_approx(game.attack_multiplier(), 1.75))
    game.current_critical = true
    assert(is_equal_approx(game.attack_multiplier(), 4.55))
    game.use_dash()
    assert(game.dash_time > 0)
    game.vision_time = 0
    game.use_vision()
    assert(game.vision_time > 0)
    game.pulse_cooldown = 0
    game.use_pulse()
    assert(game.pulse_cooldown > 0)
    game.health = 100
    game.energy = 200
    game.save_game()
    game.queue_free()
    await process_frame
    var resumed = load("res://main.tscn").instantiate()
    root.add_child(resumed)
    await process_frame
    resumed.set_process(false)
    resumed.set_physics_process(false)
    assert(resumed.health == 100 and resumed.energy == 200)
    var endless = load("res://endless.tscn").instantiate()
    root.add_child(endless)
    await process_frame
    endless.set_process(false)
    endless.set_physics_process(false)
    assert(endless.implant_level("eyes") == 3 and endless.max_health() == 137 and endless.health == 137)
    assert(endless.max_energy() == 250.0 and endless.energy == 250.0)
    print("PASS: existing saves, bought implants, story activation and endless stats")
    resumed.queue_free()
    endless.queue_free()
    quit()
