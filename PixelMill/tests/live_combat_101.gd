extends SceneTree
var game: Node
var sequence: Array[int] = []
func _initialize() -> void: call_deferred("run")
func key(code: Key, pressed: bool) -> void:
    var event := InputEventKey.new()
    event.keycode = code
    event.pressed = pressed
    Input.parse_input_event(event)
func run() -> void:
    Engine.max_fps = 60
    game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    root.get_node("Localizer").overlay.hide()
    game.start_game(true)
    game.cinematics.finish(true)
    game.hero = Vector2(400, game.FLOOR)
    game.camera_x = 400
    game.facing = 1
    game.weapon_index = 2
    game.energy = 100
    game.earned_boss_rewards.clear(); game.earned_boss_rewards.append_array([0, 1, 2])
    game.enemy_alive = true
    game.enemy_hp = 500
    game.enemy_x = 465
    game.enemy_type = 0
    game.boss_active = false
    game.enemy_stagger = 20.0
    game.invulnerable = 0.0
    game.turrets.clear()
    game.hazards.clear()
    game.platforms.clear()
    var observed_hp := 500
    var observed_energy := 100.0
    var saw_dash := false
    var saw_jump := false
    var saw_air_attack := false
    var observed := -1
    for frame in range(180):
        if frame in [10, 18, 26, 67]: key(KEY_J, true)
        if frame in [11, 19, 27, 68]: key(KEY_J, false)
        if frame == 95: key(KEY_K, true)
        if frame == 96: key(KEY_K, false)
        if frame == 58: key(KEY_SPACE, true)
        if frame == 61: key(KEY_SPACE, false)
        await physics_frame
        game.enemy_x = 465.0; game.enemy_stagger = 20.0
        if game.attack_time > 0.0 and game.combo_step != observed:
            observed = game.combo_step
            sequence.append(observed)
        if game.dash_time > 0.0: saw_dash = true
        if game.hero.y < game.FLOOR - 15: saw_jump = true
        if game.hero.y < game.FLOOR - 15 and game.attack_time > 0.0: saw_air_attack = true
        if frame == 45:
            observed_hp = game.enemy_hp
            observed_energy = game.energy
    print("LIVE hp_after_combo=", observed_hp, " energy=", observed_energy, " sequence=", sequence, " dash=", saw_dash, " jump=", saw_jump, " air_attack=", saw_air_attack)
    assert(observed_hp <= 485, "Three attacks must hit in the running scene")
    assert(observed_energy < 86.0, "Three attacks must spend energy")
    assert(sequence.size() >= 3 and sequence.slice(0, 3) == [0, 1, 2], "Real input must start the 3 attacks")
    assert(saw_dash and saw_jump and saw_air_attack)
    game.queue_free()
    await process_frame
    quit()
