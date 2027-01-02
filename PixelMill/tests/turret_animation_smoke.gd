extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    game.sound_pool.clear()
    game.set_process(false)
    game.set_physics_process(false)
    game.start_game(true)
    game.room = 3
    game.enter_room()
    game.hazards.clear()
    game.loot_items.clear()
    game.hero = Vector2(250, game.FLOOR)
    assert(game.turrets.size() == 1)
    var turret: Dictionary = game.turrets[0]
    turret["timer"] = 0.7
    game.turrets[0] = turret
    game.turret_visual.reset()
    game.turret_visual.update(game.turrets, 0.01)
    game.update_level_systems(0.3)
    game.turret_visual.update(game.turrets, 0.3)
    assert(game.enemy_projectiles.is_empty(), "No shot during charge")
    game.notification(CanvasItem.NOTIFICATION_DRAW)
    game.update_level_systems(0.41)
    game.turret_visual.update(game.turrets, 0.01)
    assert(game.enemy_projectiles.size() == 1, "One shot after charge")
    assert(absf(game.enemy_projectiles[0].x - 345.0) < 0.01, "Shot originates at left muzzle")
    assert(game.projectile_directions[0] == -1)
    assert(float(game.turret_visual.states[390.0]["recoil"]) > 0, "Real shot triggers recoil")
    game.notification(CanvasItem.NOTIFICATION_DRAW)
    game.turret_visual.update(game.turrets, 0.4)
    assert(float(game.turret_visual.states[390.0]["recoil"]) == 0, "Recoil decays")
    game.hero.x = 500
    turret = game.turrets[0]
    turret["timer"] = 0.05
    game.turrets[0] = turret
    game.turret_visual.update(game.turrets, 0.01)
    game.update_level_systems(0.06)
    game.turret_visual.update(game.turrets, 0.01)
    assert(game.enemy_projectiles.size() == 2)
    assert(absf(game.enemy_projectiles[1].x - 435.0) < 0.01 and game.projectile_directions[1] == 1, "Shot originates at right muzzle")
    game.turrets.clear()
    game.turret_visual.update(game.turrets, 0.01)
    assert(game.turret_visual.states.is_empty(), "Removed turrets release animation state")
    print("PASS: charge, real projectile muzzle and direction, recoil, recovery, removal")
    game.queue_free()
    await process_frame
    quit()
