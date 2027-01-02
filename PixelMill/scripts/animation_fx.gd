extends RefCounted
## Procedural effects only: no gameplay state, allocations are limited per frame.
## All positions are in world coordinates; caller retains/restores the world transform.

static func hero(game: Node2D) -> void:
    var p: Vector2 = game.hero
    var direction: float = float(game.attack_facing if game.attack_time > 0.0 else game.facing)
    var t: float = float(game.elapsed)
    if game.dash_time > 0.0:
        # Low dust trail stays near the floor and does not hide the hero.
        for i in range(4):
            var radius := 2.0 + float(i % 2) * 1.5
            var off := Vector2(-direction * (10.0 + i * 9.0), -2.0 - float(i % 2) * 3.0)
            game.draw_circle(p + off, radius, Color(0.70, 0.67, 0.58, 0.34 - i * 0.05))
    if game.hero_land_time > 0.0:
        var a: float = clampf(float(game.hero_land_time) / 0.16, 0.0, 1.0)
        for side in [-1.0, 1.0]:
            for i in range(2):
                game.draw_circle(p + Vector2(side * (8.0 + (1.0 - a) * (10.0 + i * 4.0)), -3.0 - i * 3.0), 2.4 + i, Color(0.72, 0.69, 0.61, a * 0.30))
    if game.block_held:
        # A compact glint in front of the current guard; never a spherical shield.
        var accent := Color("e1bb8a") if game.weapon_index in [-1, 0, 1] else Color("86dcd9")
        var guard := p + Vector2(direction * 23.0, -51.0)
        for i in range(3):
            var a := t * 3.0 + float(i) * TAU / 3.0
            game.draw_circle(guard + Vector2(cos(a) * 5.0, sin(a) * 7.0), 1.25, Color(accent, 0.38))
    if game.attack_held and game.can_charge_attack():
        var charge: float = clampf(float(game.attack_charge) / float(game.CHARGE_SECONDS), 0.0, 1.0)
        var center := p + Vector2(direction * 20.0, -53.0)
        for i in range(4):
            var a := t * 7.0 + TAU * i / 4.0
            var spread := 8.0 + 5.0 * (1.0 - charge)
            game.draw_circle(center + Vector2(cos(a), sin(a)) * spread, 1.1 + charge, Color(0.54, 0.87, 0.90, 0.22 + charge * 0.25))
    if game.attack_time <= 0.0 or game.attack_duration <= 0.0: return
    var progress: float = clampf(1.0 - float(game.attack_time) / float(game.attack_duration), 0.0, 1.0)
    # Flecks appear near the working hand only during the contact phase.
    if progress < 0.28 or progress > 0.72: return
    var strength := sin((progress - 0.28) / 0.44 * PI)
    var weapon: int = int(game.attack_weapon_index)
    var accent := Color("a4e3e5") if weapon in [2, 4] else Color("f5b678")
    var center := p + Vector2(direction * (35.0 if weapon != 1 else 41.0), -47.0)
    for i in range(4):
        var angle := float(i) * TAU / 4.0 + t * 2.5
        var r := (5.0 + float(i % 2) * 4.0) * (0.6 + strength * 0.4)
        game.draw_circle(center + Vector2(cos(angle) * r, sin(angle) * r * 0.7), 1.4 + strength * 0.8, Color(accent, 0.6 * strength))
    if weapon == 1:
        for i in range(3):
            var dust := p + Vector2(direction * (18.0 + 7.0 * i), -2.0)
            game.draw_circle(dust, 2.0 + strength * 3.0, Color(0.75, 0.62, 0.51, strength * 0.3))

static func boss(game: Node2D) -> void:
    if not game.boss_active or not game.enemy_alive: return
    var boss = game.beast_bosses
    var id: int = game.boss_identity()
    var t: float = game.elapsed
    var floor_y: float = game.FLOOR
    var pos := Vector2(game.enemy_x, floor_y - float(boss.altitude))
    var warm := Color("f2a86c")
    var cool := Color("8be3e5")
    if id == 0 and boss.charge > 0.0:
        # Furnace embers trail the rushing wolf.
        for i in range(4):
            var ember := pos + Vector2(-float(boss.charge_dir) * (25 + i * 12), -25 - i * 7)
            game.draw_circle(ember, 1.5 + i * 0.3, Color(warm, 0.35 - i * 0.05))
    elif id == 1 and boss.grip:
        var clamp_center: Vector2 = game.hero + Vector2(0, -57)
        for i in range(4):
            var a := t * 2.5 + TAU * i / 4.0
            game.draw_circle(clamp_center + Vector2(cos(a) * 10, sin(a) * 7), 1.4, Color(warm, 0.4))
    elif id == 2 and boss.paw_left > 0 and game.boss_attack_fx > 0.0:
        for i in range(4):
            var dx := signf(game.hero.x - game.enemy_x) * (25.0 + i * 9.0)
            game.draw_circle(pos + Vector2(dx, -3.0 - i % 2 * 3.0), 2.0 + game.boss_attack_fx * 3.0, Color(warm, 0.25))
    elif id == 3 and boss.altitude > 0.0:
        for i in range(3):
            var a := t * 4.0 + TAU * i / 3.0
            game.draw_circle(pos + Vector2(cos(a) * 19.0, -52.0 + sin(a) * 9.0), 1.7, Color(cool, 0.35))
    elif id == 4 and boss.stunned > 0.0:
        for i in range(3):
            var a := t * 3.0 + TAU * i / 3.0
            game.draw_circle(pos + Vector2(cos(a) * 18.0, -145.0 + sin(a) * 4.0), 2.0, Color(warm, 0.5))
