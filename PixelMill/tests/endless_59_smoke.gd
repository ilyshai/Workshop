extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var story_path := "user://deadworkshop_alpha_2_6_50_rooms.cfg"
    var story := ConfigFile.new()
    story.set_value("progress", "room", 37)
    story.set_value("progress", "health", 80)
    story.set_value("progress", "health_scale", 100)
    assert(story.save(story_path) == OK)
    var before := FileAccess.get_file_as_bytes(story_path)
    var game = load("res://endless.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.sound_pool.clear()
    game.difficulty = 0
    assert(game.is_endless_mode() and game.endless_room == 1)
    assert(game.total_enemies >= 1 and game.total_enemies <= 4)
    assert(game.branch_destination(game.room) == -1)
    game.rng.seed = 4488
    var zones := {}
    for i in range(200):
        var regular: int = game.roll_room(3)
        var boss: int = game.roll_room(10)
        assert(regular % 10 != 9 and boss % 10 == 9)
        zones[int(regular / 10)] = true
    assert(zones.size() == 5)
    game.total_enemies = 3
    game.defeated_in_room = 0
    game.additional_enemies.assign([
        {"x": 520.0, "hp": 1, "type": 0, "cooldown": 1.0, "windup": 0.0, "stagger": 0.0, "facing": -1.0, "flash": 0.0},
        {"x": 620.0, "hp": 1, "type": 1, "cooldown": 1.0, "windup": 0.0, "stagger": 0.0, "facing": -1.0, "flash": 0.0}
    ])
    game.boss_active = false
    for i in range(3):
        game.enemy_alive = true
        game.enemy_hp = 1
        game.damage_enemy(1)
        assert(game.defeated_in_room == i + 1)
        assert(game.enemy_alive == (i < 2))
    assert(int(game.profile.bolts) == 0 and game.additional_enemies.is_empty())
    # Hammer hits multiple robots at once while the primary stays out of range.
    game.total_enemies = 3
    game.defeated_in_room = 0
    game.enemy_alive = true
    game.enemy_x = 700
    game.enemy_hp = 10
    game.hero = Vector2(400, game.FLOOR)
    game.attack_facing = 1
    game.attack_weapon_index = 1
    game.current_charged = false
    game.additional_enemies.assign([
        {"x":450.0,"hp":2,"type":0,"cooldown":1.0,"windup":0.0,"stagger":0.0,"facing":-1.0,"flash":0.0},
        {"x":350.0,"hp":2,"type":1,"cooldown":1.0,"windup":0.0,"stagger":0.0,"facing":1.0,"flash":0.0}
    ])
    game.resolve_weapon_hit()
    assert(game.enemy_hp == 10 and game.additional_enemies.is_empty() and game.defeated_in_room == 2)
    # A thrown disk hits the closest additional robot, not the primary behind it.
    game.total_enemies = 2
    game.defeated_in_room = 0
    game.enemy_x = 650
    game.enemy_hp = 10
    game.attack_weapon_index = 4
    game.additional_enemies.assign([{"x":500.0,"hp":5,"type":0,"cooldown":1.0,"windup":0.0,"stagger":0.0,"facing":-1.0,"flash":0.0}])
    game.player_discs.clear()
    game.resolve_weapon_hit()
    game.update_player_discs(0.5)
    assert(game.enemy_hp == 10 and game.additional_enemies[0].hp == 2 and game.player_discs.is_empty())
    # An additional robot can attack the hero after its windup.
    game.health = 50
    game.invulnerable = 0.0
    game.hero_hurt_time = 0.0
    game.combat_hitstop = 0.0
    game.attack_time = 0.0
    game.attack = false
    game.hero.x = 400
    game.enemy_x = 800
    game.additional_enemies[0].x = 460.0
    game.additional_enemies[0].facing = -1.0
    game.additional_enemies[0].stagger = 0.0
    game.additional_enemies[0].windup = 0.01
    game._physics_process(0.02)
    assert(game.health == 40)
    game.additional_enemies.clear()
    game.enemy_alive = false
    game.turrets.clear()
    game.hero.x = 965
    var previous: int = game.endless_room
    var previous_room: int = game.room
    assert(game.move_corridor(1) and game.endless_room == previous + 1)
    assert(game.previous_visual_room(game.room) == previous_room and game.previous_corridor_room(game.room) == -1)
    game.additional_enemies.clear()
    game.endless_room = 10
    game.room = 49
    game.boss_active = true
    game.enemy_alive = true
    game.enemy_hp = 1
    game.total_enemies = 1
    game.defeated_in_room = 0
    game.damage_enemy(1)
    assert(not game.enemy_alive and game.mode == "play", "Boss must not trigger story cutscene")
    assert(game.bosses_defeated == 1 and int(game.profile.bolts) == 5)
    game.room = 0
    game.boss_active = false
    game.setup_enemy()
    assert(game.enemy_hp == 6, "First boss makes later robots tougher")
    game.room = 9
    game.boss_active = true
    game.setup_enemy()
    assert(game.enemy_hp == 32, "First boss makes later bosses tougher")
    var profile = game.Profile.load_profile()
    assert(profile.bolts == 5)
    var shop = load("res://shop.tscn").instantiate()
    root.add_child(shop)
    await process_frame
    assert(shop.try_buy(0) and int(shop.profile.bolts) == 0 and int(shop.profile.health) == 1)
    assert(not shop.try_buy(1), "Insufficient bolts cannot buy")
    assert(game.Profile.load_profile().health == 1)
    shop.queue_free()
    game.profile = game.Profile.load_profile()
    assert(game.max_health() == 82, "Shop health bonus is applied in endless mode")
    game.boss_active = true
    game.enemy_alive = true
    game.enemy_hp = 1
    game.defeated_in_room = 0
    game.damage_enemy(1)
    assert(game.bosses_defeated == 2 and game.profile.bolts == 7, "Second boss awards more bolts")
    game.boss_active = false
    game.room = 0
    game.setup_enemy()
    assert(game.enemy_hp == 8, "Enemies continue to scale after the second boss")
    game.health = 10
    game.invulnerable = 0
    game.shield_time = 0
    game.parry_window = 0
    game.block_held = false
    game.apply_damage(0)
    assert(game.run_over and game.mode == "endless_game_over")
    assert(FileAccess.get_file_as_bytes(story_path) == before, "Endless and store must not modify story save")
    print("PASS: random zones, 1–4 simultaneous enemies, boss rewards/scaling, shop, game over, isolated story save")
    game.queue_free()
    await process_frame
    quit()
