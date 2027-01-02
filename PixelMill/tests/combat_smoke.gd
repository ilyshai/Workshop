extends SceneTree
var game: Node
func _initialize() -> void:
    call_deferred("check_combat")
func reset_fight() -> void:
    game.start_game(true)
    game.set_process(false)
    game.set_physics_process(false)
    game.hero = Vector2(400, game.FLOOR)
    game.vel = Vector2.ZERO
    game.facing = 1
    game.enemy_x = 460
    game.enemy_hp = 20
    game.rng.seed = 12345
    game.enemy_alive = true
    game.boss_active = false
    game.enemy_type = 0
    game.hazards.clear()
    game.turrets.clear()
    game.platforms.clear()
func check_combat() -> void:
    game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    # The dummy audio backend retains voices when many attacks run in one frame.
    # These deterministic checks exercise combat; sound assets are unchanged.
    game.sound_pool.clear()
    reset_fight()
    game.perform_octagon_attack()
    assert(game.enemy_hp == 20, "Damage must not happen on input")
    game.update_player_combat(0.08)
    assert(game.enemy_hp == 20, "Windup must be harmless")
    game.update_player_combat(0.06)
    assert(game.enemy_hp == 19, "Contact frame must deal one hit")
    game.update_player_combat(0.27)
    assert(game.enemy_hp == 19, "One hit per swing")
    game.perform_octagon_attack()
    assert(game.combo_step == 1)
    game.update_player_combat(0.24)
    assert(game.enemy_hp == 18)
    game.update_player_combat(0.27)
    game.enemy_x = 460
    game.perform_octagon_attack()
    assert(game.combo_step == 2)
    assert(game.attack_burst_charged)
    game.update_player_combat(0.30)
    assert(game.enemy_hp == 16, "Finisher must deal two damage")
    assert(game.octagon_burst > 0)
    assert(game.combat_hitstop > 0)
    reset_fight()
    game.enemy_x = 330
    game.perform_octagon_attack()
    game.update_player_combat(0.25)
    assert(game.enemy_hp == 20, "Forward attack must not hit behind")
    reset_fight()
    game.perform_octagon_attack()
    game.apply_damage(460)
    game.update_player_combat(0.30)
    assert(game.enemy_hp == 20, "Hurt cancels pending attack")
    reset_fight()
    game.perform_octagon_attack()
    var remaining: float = game.attack_time
    game.paused = true
    game._physics_process(0.20)
    assert(is_equal_approx(game.attack_time, remaining), "Pause freezes attack")
    game.paused = false
    game.enter_room()
    assert(not game.attack_hit_pending)
    # All ordinary enemy archetypes: tell -> impact -> recovery.
    for kind in range(5):
        reset_fight()
        game.enemy_type = kind
        game.enemy_attack_cooldown = 0
        game.enemy_direction = -1
        game.update_regular_enemy(0.01)
        assert(game.enemy_state == "windup")
        assert(game.health == 100)
        game.update_regular_enemy(0.25)
        assert(game.health == 100, "No damage during telegraph")
        game.update_regular_enemy(0.60)
        if kind == 2:
            assert(game.enemy_projectiles.size() == 1)
        else:
            assert(game.health == 80)
        var hp: int = game.health
        game.update_regular_enemy(0.50)
        assert(game.health == hp, "No repeated damage per strike")
        assert(game.enemy_recovery > 0)
        game.update_regular_enemy(0.01)
        assert(game.enemy_state == "recover")
        # A hit interrupts an ordinary enemy's windup.
        game.enemy_recovery = 0
        game.enemy_attack_timer = 0.5
        game.enemy_strike_pending = true
        game.damage_enemy(1)
        assert(game.enemy_attack_timer == 0)
        assert(not game.enemy_strike_pending)
        assert(game.enemy_stagger > 0)
        for direction in [-1.0, 1.0]:
            for frame in range(4):
                game.enemy_direction = direction
                game.enemy_state = ["patrol", "chase", "windup", "strike"][frame]
                game.enemy_anim = 0.1
                game.enemy_attack_timer = 0.3 if frame == 2 else 0.1 if frame == 3 else 0.0
                game.enemy_strike_fx = 0.1 if frame == 3 else 0.0
                game.notification(CanvasItem.NOTIFICATION_DRAW)
    # Exercise all visual boss attacks and every player pose at both upgrade states.
    for boss in range(5):
        game.room = game.BOSS_ROOMS[boss]
        game.enter_room()
        game.mode = "play"
        game.boss_active = true
        for phase in range(3):
            game.boss_telegraph = 0.5 if phase == 0 else 0.0
            game.boss_attack_fx = 0.5 if phase == 1 else 0.0
            game.notification(CanvasItem.NOTIFICATION_DRAW)
    for stage in [0, 5]:
        game.upgrades = stage
        for pose in range(8):
            game.hero_hurt_time = 0.1 if pose == 7 else 0.0
            game.attack_duration = 0.32
            game.attack_time = 0.32 * (0.9 if pose == 3 else 0.5 if pose == 4 else 0.2) if pose in [3,4,5] else 0.0
            game.hero.y = game.FLOOR - (60 if pose == 6 else 0)
            game.vel.x = 90 if pose in [1,2] else 0
            game.hero_step = float(pose)
            game.notification(CanvasItem.NOTIFICATION_DRAW)
    print("PASS: delayed single-hit contact, three-hit combo and finisher, facing, hurt cancel, pause/reset, all five enemy windup/strike/recovery cycles, interruption, enemy/player/boss drawing")
    for player in game.sound_pool:
        player.stop()
        player.stream = null
    await create_timer(0.1).timeout
    game.queue_free()
    await process_frame
    quit(0)
