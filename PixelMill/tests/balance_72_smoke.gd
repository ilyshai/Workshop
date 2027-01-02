extends SceneTree
const Catalog = preload("res://scripts/weapon_catalog.gd")
const Profile = preload("res://scripts/endless_profile.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
    assert(Profile.WEAPON_PRICES == [30, 50, 75, 100])
    assert(Catalog.get_weapon(0).damage == 10 and Catalog.get_weapon(1).damage == 25)
    assert(Catalog.get_weapon(2).damage == 5 and absf(Catalog.get_weapon(2).duration * 3 - 0.23) < 0.001)
    assert(Catalog.get_weapon(4).damage == 5)
    var game = load("res://endless.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.sound_pool.clear()
    game.difficulty = 0
    game.boss_active = false
    game.bosses_defeated = 0
    game.setup_enemy()
    assert(game.enemy_hp == 100 and game.incoming_damage_value() == 10)
    game.boss_active = true
    game.setup_enemy()
    assert(game.enemy_hp == 500)
    game.bosses_defeated = 1
    game.setup_enemy()
    assert(game.enemy_hp == 625 and game.incoming_damage_value() == 13)
    game.boss_active = false
    game.setup_enemy()
    assert(game.enemy_hp == 125)
    game.bosses_defeated = 2
    game.setup_enemy()
    assert(game.enemy_hp == 157 and game.incoming_damage_value() == 16)
    game.bosses_defeated = 0
    game.hero = Vector2(300, game.FLOOR)
    game.enemy_x = 400
    game.enemy_alive = true
    game.enemy_hp = 100
    game.additional_enemies.assign([{"x": 420.0, "hp": 100, "type": 0, "cooldown": 1.0, "windup": 0.0, "stagger": 0.0, "facing": -1.0, "flash": 0.0}])
    game.player_discs.assign([{"pos": Vector2(350, game.FLOOR - 50), "dir": 1.0, "damage": 5, "remaining": 320.0, "special": false}])
    game.update_player_discs(0.1)
    assert(game.enemy_hp == 65 and game.additional_enemies[0].hp == 65)
    game.additional_enemies.clear()
    game.boss_active = true
    game.enemy_alive = true
    game.enemy_hp = 1
    game.profile.bolts = 0
    game.damage_enemy(1)
    assert(game.profile.bolts >= 1 and game.profile.bolts <= 3 and game.bosses_defeated == 1)
    print("PASS: weapon stats, shop prices, robot and boss scaling, area disk, boss reward")
    game.queue_free()
    quit()
