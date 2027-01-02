extends SceneTree
func _initialize() -> void: call_deferred("run")
func key(code: Key, pressed: bool) -> void:
    var e := InputEventKey.new(); e.keycode = code; e.pressed = pressed
    Input.parse_input_event(e)
func run() -> void:
    Engine.max_fps = 60
    var g = load("res://main.tscn").instantiate()
    root.add_child(g); await process_frame
    root.get_node("Localizer").overlay.hide()
    g.start_game(true); g.cinematics.finish(true)
    g.hazards.clear(); g.turrets.clear(); g.platforms.clear()
    g.recovery_stage = 0; g.weapon_index = 2
    for kind in [21, 20, 22, 23]:
        g.hero = Vector2(400, g.FLOOR); g.vel = Vector2.ZERO
        g.facing = 1; g.enemy_type = kind; g.boss_active = false; g.enemy_alive = true
        g.enemy_x = 490 if kind == 21 else 565
        g.enemy_hp = g.enemy_max_health(); g.enemy_stagger = 0.0
        g.enemy_attack_cooldown = 0.15; g.enemy_attack_timer = 0.0
        g.enemy_recovery = 0.0; g.enemy_projectiles.clear()
        g.primary_special.clear(); g.dog_lunge_time = 0.0
        g.health = g.max_health(); g.energy = 100; g.invulnerable = 0.0
        g.notice_text = ["ДРОН", "РОБОТ-СОБАКА", "БРОНИРОВАННЫЙ СОЛДАТ", "ТЯЖЁЛЫЙ РОБОТ"][kind - 20]
        g.notice_time = 2.0
        for frame in range(150):
            if frame == 75: key(KEY_J, true)
            if frame == 76: key(KEY_J, false)
            await physics_frame
            g.health = g.max_health()
        print("SHOWCASE type=", kind, " state=", g.enemy_state)
    g.queue_free(); await process_frame; quit()
