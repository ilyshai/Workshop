extends SceneTree
func _initialize() -> void: call_deferred("run")
func touch(g: Node, point: Vector2, pressed: bool) -> void:
    var e := InputEventScreenTouch.new()
    e.index = 2
    e.pressed = pressed
    e.position = point * g.get_viewport_rect().size / Vector2(g.W, g.H)
    g._input(e)
func run() -> void:
    var g = load("res://main.tscn").instantiate()
    root.add_child(g)
    await process_frame
    g.set_process(false); g.set_physics_process(false)
    g.start_game(true); g.cinematics.finish(true)
    g.hero = Vector2(400, g.FLOOR); g.weapon_index = 2; g.energy = 100
    g.enemy_alive = true; g.enemy_x = 450; g.enemy_hp = 500; g.enemy_stagger = 30.0
    g.hazards.clear(); g.turrets.clear(); g.platforms.clear()
    touch(g, g.ACTION_ATTACK, true); touch(g, g.ACTION_ATTACK, false)
    g._physics_process(1.0 / 60.0)
    assert(g.attack_time > 0.0 and g.combo_step == 0)
    touch(g, g.ACTION_ATTACK, true); touch(g, g.ACTION_ATTACK, false)
    g._physics_process(1.0 / 60.0)
    assert(g.attack_queued)
    var second := false
    for i in range(18):
        g.enemy_x = 450
        g._physics_process(1.0 / 60.0)
        if g.combo_step == 1: second = true
    assert(second and not g.attack_queued)
    g.attack_cooldown = 0; g.attack_time = 0
    touch(g, g.ACTION_ATTACK, true); touch(g, g.ACTION_ATTACK, false)
    g._physics_process(1.0 / 60.0)
    assert(g.attack_time > 0.0)
    touch(g, g.QUICK_PARRY, true)
    assert(g.block_held and not g.attack_hit_pending and not g.attack_queued)
    touch(g, g.QUICK_PARRY, false)
    assert(not g.block_held)
    print("PASS: synthetic touch attack, buffered second strike, block cancellation")
    g.queue_free(); await process_frame; quit()
