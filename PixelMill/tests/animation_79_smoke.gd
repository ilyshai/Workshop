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
    game.hero = Vector2(400, game.FLOOR)
    game.enemy_x = 550
    for weapon in [-1, 0, 1, 2, 4]:
        game.weapon_index = weapon
        game.attack_weapon_index = weapon
        for step in range(6):
            game.attack_duration = 0.4
            game.attack_time = 0.4 * (1.0 - (step + 0.5) / 6.0)
            game.notification(CanvasItem.NOTIFICATION_DRAW)
        game.attack_time = 0
        game.block_held = true
        game.notification(CanvasItem.NOTIFICATION_DRAW)
        game.block_held = false
    game.dash_time = 0.12
    game.hero_land_time = 0.1
    game.notification(CanvasItem.NOTIFICATION_DRAW)
    game.dash_time = 0
    for kind in [0, 1, 2, 3, 4, 7, 8]:
        game.enemy_type = kind
        game.boss_active = false
        game.enemy_alive = true
        game.primary_special = {"type":kind, "x":550.0, "facing":-1.0, "windup":0.3, "max_windup":0.6, "strike":0.2}
        game.enemy_state = "windup"
        game.enemy_attack_timer = 0.3
        game.enemy_attack_duration = 0.6
        game.notification(CanvasItem.NOTIFICATION_DRAW)
    for i in range(5):
        game.room = game.BOSS_ROOMS[i]
        game.boss_active = true
        game.enemy_alive = true
        game.beast_bosses.reset()
        game.beast_bosses.charge = 0.2
        game.beast_bosses.grip = i == 1
        game.beast_bosses.paw_left = 2
        game.beast_bosses.altitude = 100 if i == 3 else 0
        game.beast_bosses.stunned = 1 if i == 4 else 0
        game.boss_attack_fx = 0.3
        game.notification(CanvasItem.NOTIFICATION_DRAW)
    print("PASS: hero weapon/guard/dash, seven enemies, five boss effects render")
    game.queue_free()
    await create_timer(0.5).timeout
    quit()
