extends SceneTree
const Catalog = preload("res://scripts/factory_enemies.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
    assert(Catalog.DATA.size() == 20 and Catalog.BOSS_NAMES.size() == 5)
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.sound_pool.clear()
    game.start_game(true)
    game.difficulty = 0
    game.turrets.clear()
    game.hero = Vector2(500, game.FLOOR)
    for i in range(20):
        game.enemy_type = i
        game.enemy_alive = true
        game.enemy_stagger = 0
        game.enemy_recovery = 0
        game.enemy_attack_timer = 0
        game.enemy_attack_cooldown = 0
        game.enemy_x = 570
        game.enemy_hp = 100
        game.update_regular_enemy(0.01)
        assert(game.enemy_attack_timer > 0, "No attack windup for %d" % i)
        game.update_regular_enemy(float(Catalog.DATA[i][0]))
        game.notification(CanvasItem.NOTIFICATION_DRAW)
    game.enemy_alive = true
    game.enemy_x = 550
    game.enemy_hp = 100
    game.hero = Vector2(500, game.FLOOR)
    game.attack_weapon_index = -1
    game.attack_facing = 1
    game.current_charged = false
    game.combo_step = 0
    game.upgrades = 0
    game.resolve_octagon_hit()
    assert(game.enemy_hp == 95)
    for i in range(5):
        game.room = game.BOSS_ROOMS[i]
        game.boss_active = true
        assert(game.boss_patterns().size() == 4)
        game.notification(CanvasItem.NOTIFICATION_DRAW)
    print("PASS: 20 enemy windups, five boss move sets, wrench damage")
    game.queue_free()
    quit()
