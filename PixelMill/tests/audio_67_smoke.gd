extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://tests/audio_probe.gd").new()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.start_game(true)
    var sounds := []
    for weapon in [-1, 0, 1, 2, 4]:
        game.played.clear()
        game.weapon_index = weapon
        game.energy = 100
        game.attack_time = 0
        game.hero_hurt_time = 0
        game.block_held = false
        game.perform_octagon_attack()
        assert(game.played.size() == 1)
        assert(game.played[0] == game.weapon_attack_sound(weapon))
        sounds.append(game.played[0])
    for i in range(sounds.size()):
        assert(sounds[i] != null and sounds[i].get_length() > 0.1)
        for j in range(i): assert(sounds[i] != sounds[j])
    game.played.clear()
    game.enemy_alive = true
    game.enemy_hp = 20
    game.damage_enemy(1)
    assert(game.played.size() == 1 and game.played[0] == game.sfx_robot_impact)
    game.played.clear()
    game.turrets.assign([{"x": 500.0, "hp": 20}])
    game.hit_turret(0, 1)
    assert(game.played.size() == 1 and game.played[0] == game.sfx_robot_impact)
    game.played.clear()
    game.hit_turret(99, 1)
    assert(game.played.is_empty())
    var endless = load("res://tests/audio_endless_probe.gd").new()
    root.add_child(endless)
    await process_frame
    endless.set_process(false)
    endless.set_physics_process(false)
    endless.played.clear()
    endless.enemy_alive = true
    endless.enemy_hp = 20
    endless.damage_enemy(1)
    assert(endless.played.size() == 1 and endless.played[0] == endless.sfx_robot_impact)
    endless.played.clear()
    endless.additional_enemies.assign([{"x": 600.0, "hp": 20, "stagger": 0.0, "windup": 0.0, "flash": 0.0}])
    endless.damage_additional(0, 1)
    assert(endless.played.size() == 1 and endless.played[0] == endless.sfx_robot_impact)
    game.queue_free()
    endless.queue_free()
    print("PASS: five distinct attack sounds, robot and turret impacts in both modes")
    quit()
