extends SceneTree
const Walk = preload("res://scripts/walk_animation.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var combinations := {}
    for frame in range(6):
        var state: Dictionary = Walk.stance((float(frame) + 0.5) / 3.0 / 0.65, 200.0, 0.0)
        assert(state.frame == frame)
        combinations["%d:%d" % [state.pose, state.legs_pose]] = true
    assert(combinations.size() == 6)
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.set_process(false)
    game.set_physics_process(false)
    game.start_game(true)
    game.vel.x = 160
    for weapon in [-1, 0, 1, 2, 4]:
        game.weapon_index = weapon
        for implant_count in [0, 5]:
            game.upgrades = implant_count
            for frame in range(6):
                game.hero_step = (float(frame) + 0.5) / 3.0 / 0.65
                game.notification(CanvasItem.NOTIFICATION_DRAW)
    for weapon in [-1, 0, 1, 4]:
        game.weapon_index = weapon
        game.attack_weapon_index = weapon
        for frame in range(6):
            game.attack_time = game.attack_duration * (1.0 - (float(frame) + 0.5) / 6.0)
            game.notification(CanvasItem.NOTIFICATION_DRAW)
    print("PASS: six distinct walking phases; all weapons and implant stages render")
    game.queue_free()
    await process_frame
    quit()
