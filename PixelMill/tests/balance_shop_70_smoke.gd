extends SceneTree
const Profile = preload("res://scripts/endless_profile.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.sound_pool.clear()
    game.difficulty = 0
    game.start_game(true)
    game.room = 0
    game.boss_active = false
    game.upgrades = 0
    for weapon in [-1, 0, 1, 2, 4]:
        game.weapon_index = weapon
        game.attack_weapon_index = weapon
        game.enemy_alive = true
        game.enemy_hp = game.enemy_max_health()
        game.hero = Vector2(400, game.FLOOR)
        game.facing = 1
        game.attack_facing = 1
        game.current_charged = false
        game.turrets.clear()
        var hits := 0
        while game.enemy_alive and hits < 20:
            game.enemy_x = 450
            game.combo_step = hits % 3
            if weapon == 4:
                game.resolve_weapon_hit()
                game.update_player_discs(0.1)
            else:
                game.resolve_octagon_hit()
            hits += 1
        var expected: Dictionary = {-1: 12, 0: 4, 1: 1, 2: 6, 4: 2}
        assert(hits == expected[weapon], "Unexpected hits for %d: %d" % [weapon, hits])
    var profile := {"bolts": 100, "health": 0, "damage": 0, "supplies": 0, "best_room": 0}
    assert(Profile.save_profile(profile) == OK)
    var shop = load("res://shop.tscn").instantiate()
    root.add_child(shop)
    await process_frame
    for i in range(3):
        var tap := InputEventScreenTouch.new()
        tap.pressed = true
        tap.index = i
        tap.position = shop.BUY_RECTS[i].get_center() * shop.get_viewport_rect().size / Vector2(960, 540)
        shop._input(tap)
    var saved := Profile.load_profile()
    assert(saved.health == 1 and saved.damage == 1 and saved.supplies == 1 and saved.bolts == 85)
    shop.queue_free()
    var endless = load("res://endless.tscn").instantiate()
    root.add_child(endless)
    await process_frame
    endless.set_process(false)
    endless.set_physics_process(false)
    endless.sound_pool.clear()
    endless.difficulty = 0
    endless.start_endless()
    assert(endless.profile.health == 1 and endless.max_health() == 82 and endless.health == 82)
    assert(endless.med_potions == 4)
    endless.enemy_alive = true
    endless.enemy_hp = 20
    endless.damage_enemy(3)
    assert(endless.enemy_hp == 16)
    endless.turrets.assign([{"x": 500.0, "hp": 12, "max_hp": 12}])
    endless.hit_turret(0, 3)
    assert(endless.turrets[0].hp == 8)
    game.queue_free()
    endless.queue_free()
    print("PASS: easy difficulty weapon hit counts and all saved shop bonuses")
    quit()
