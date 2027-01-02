extends RefCounted
## State is stored on each robot, including robots in endless rooms.
const TYPES := []
var clouds: Array[Dictionary] = []
var boxes: Array[Dictionary] = []
var attached: Dictionary = {}
var choke_timer := 0.0
var shots: Array[Dictionary] = []
var presses: Array[Dictionary] = []

func reset() -> void:
    clouds.clear()
    boxes.clear()
    attached = {}
    choke_timer = 0.0
    shots.clear()
    presses.clear()

func remove_robot(robot: Dictionary) -> void:
    if is_same(attached, robot): attached = {}
    for i in range(presses.size() - 1, -1, -1):
        if is_same(presses[i], robot): presses.remove_at(i)

func player_restrained() -> bool:
    return not attached.is_empty() and int(attached.get("type", -1)) == 16 and bool(attached.get("attached", false))

func press_inset() -> float:
    var inset := 0.0
    for press in presses:
        inset = maxf(inset, 350.0 * clampf(float(press.get("press_elapsed", 0.0)) / 15.0, 0.0, 1.0))
    return inset

func is_hidden(robot: Dictionary) -> bool:
    return int(robot.get("type", -1)) == 0 and str(robot.get("phase", "")) == "burrow"

func can_damage(robot: Dictionary) -> bool:
    return not is_hidden(robot) and not bool(robot.get("attached", false))

func block_pressed(game: Node) -> void:
    if not attached.is_empty() and bool(attached.get("attached", false)):
        attached["attached"] = false
        attached["stun"] = 5.0
        attached["cooldown"] = 0.0
        attached["x"] = clampf(game.hero.x + 48.0, 90.0, game.W - 90.0)
        if bool(attached.get("primary", false)): game.enemy_x = float(attached["x"])
        attached = {}

func update_robot(game: Node, robot: Dictionary, delta: float) -> bool:
    var kind := int(robot.get("type", -1))
    if kind not in TYPES: return false
    var x := float(robot.get("x", 500.0))
    var dx: float = game.hero.x - x
    var direction := signf(dx) if absf(dx) > 2 else float(robot.get("facing", 1.0))
    robot["facing"] = direction
    var cooldown := maxf(0.0, float(robot.get("cooldown", 0.0)) - delta)
    var windup := maxf(0.0, float(robot.get("windup", 0.0)))
    var stun := maxf(0.0, float(robot.get("stun", 0.0)) - delta)
    robot["stun"] = stun
    if stun > 0.0:
        robot["windup"] = 0.0
        robot["cooldown"] = 0.0
        return true
    if kind == 9:
        if not presses.any(func(p): return is_same(p, robot)): presses.append(robot)
        robot["press_elapsed"] = float(robot.get("press_elapsed", 0.0)) + delta
        if float(robot["press_elapsed"]) >= 15.0:
            robot["press_elapsed"] = 0.0
            game.invulnerable = 0.0
            game.apply_damage(x, maxi(1, game.health), true)
        return true
    if kind == 16 and bool(robot.get("attached", false)):
        robot["x"] = game.hero.x
        return true
    if kind == 15 and int(robot.get("combo_left", 0)) > 0:
        var combo_timer := float(robot.get("combo_timer", 0.0)) - delta
        if combo_timer <= 0.0:
            if absf(dx) < 110.0 and game.hero.y > game.FLOOR - 110.0:
                var old_health: int = game.health
                game.apply_damage(x)
                if game.health < old_health: game.invulnerable = minf(game.invulnerable, 0.18)
            robot["strike"] = 0.20
            robot["combo_left"] = int(robot["combo_left"]) - 1
            combo_timer = 0.24
        robot["combo_timer"] = combo_timer
        return true
    if kind in [13, 17] and float(robot.get("lunge", 0.0)) > 0.0:
        robot["lunge"] = maxf(0.0, float(robot["lunge"]) - delta)
        robot["x"] = clampf(x + float(robot.get("lunge_dir", direction)) * (310.0 if kind == 13 else 380.0) * delta, 90.0, game.W - 90.0)
        if not bool(robot.get("lunge_hit", false)) and absf(game.hero.x - float(robot["x"])) < 60.0 and game.hero.y > game.FLOOR - 105.0:
            robot["lunge_hit"] = true
            game.apply_damage(float(robot["x"]), 25 if kind == 17 else -1)
        robot["strike"] = 0.2
        return true
    if kind == 7 and bool(robot.get("attached", false)):
        robot["x"] = game.hero.x
        var bite_timer := float(robot.get("bite_timer", 2.0)) - delta
        if bite_timer <= 0.0:
            game.apply_damage(game.hero.x, 10, true)
            bite_timer += 2.0
        robot["bite_timer"] = bite_timer
        return true
    if kind == 0 and str(robot.get("phase", "")) == "burrow":
        robot["x"] = move_toward(x, game.hero.x, 260.0 * delta)
        var burrow_timer := float(robot.get("burrow_timer", 1.4)) - delta
        robot["burrow_timer"] = burrow_timer
        if burrow_timer <= 0.0:
            robot["phase"] = ""
            if absf(game.hero.x - float(robot["x"])) < 55.0 and game.hero.y > game.FLOOR - 100:
                game.apply_damage(float(robot["x"]))
            robot["cooldown"] = 2.8
            robot["strike"] = 0.2
        return true
    if kind == 8 and absf(dx) < 290.0 and absf(dx) > 38.0:
        game.hero.x = clampf(game.hero.x - direction * 58.0 * delta, 25.0, game.W - 25.0)
    robot["strike"] = maxf(0.0, float(robot.get("strike", 0.0)) - delta)
    if windup > 0.0:
        windup = maxf(0.0, windup - delta)
        robot["windup"] = windup
        if windup <= 0.0:
            match kind:
                1:
                    if absf(dx) < 105.0 and game.hero.y > game.FLOOR - 100.0:
                        game.apply_damage(x, ceili(float(game.incoming_damage_value()) * 1.25))
                2:
                    for i in range(3):
                        boxes.append({"x": clampf(game.hero.x + float(i - 1) * 85.0, 45.0, game.W - 45.0), "y": game.FLOOR - 310.0 - i * 42.0, "size": [24.0, 38.0, 30.0][i], "vy": 0.0})
                3:
                    clouds.append({"x": clampf(game.hero.x, 50.0, game.W - 50.0), "remaining": 5.0, "radius": 90.0})
                4:
                    if absf(dx) < 260.0 and game.hero.y > game.FLOOR - 130.0:
                        game.apply_damage(x, maxi(1, game.health))
                7:
                    if attached.is_empty() and absf(dx) < 160.0 and game.hero.y > game.FLOOR - 120.0:
                        robot["attached"] = true
                        robot["bite_timer"] = 2.0
                        attached = robot
                8:
                    if absf(dx) < 90.0 and game.hero.y > game.FLOOR - 100.0: game.apply_damage(x)
                10:
                    if absf(dx) < 80.0 and game.hero.y > game.FLOOR - 100.0:
                        game.apply_damage(x)
                    else:
                        var origin := Vector2(x, game.FLOOR - 55.0)
                        var target: Vector2 = game.hero + Vector2(0, -45)
                        shots.append({"pos": origin, "vel": (target - origin).normalized() * 280.0})
                13, 17:
                    robot["lunge"] = 0.65 if kind == 13 else 0.9
                    robot["lunge_dir"] = direction
                    robot["lunge_hit"] = false
                15:
                    robot["combo_left"] = 3
                    robot["combo_timer"] = 0.0
                16:
                    if attached.is_empty() and absf(dx) < 75.0:
                        robot["attached"] = true
                        attached = robot
                        game.attack_time = 0.0
                        game.attack_held = false
                        game.attack_hit_pending = false
                        game.dash_time = 0.0
            robot["strike"] = 0.25
            cooldown = 2.4 if kind in [2, 3, 4] else 1.3
        robot["cooldown"] = cooldown
        return true
    if kind == 0 and cooldown <= 0.0:
        robot["phase"] = "burrow"
        robot["burrow_timer"] = 1.4
        robot["windup"] = 0.0
    else:
        var reach: float = {1: 105.0, 2: 900.0, 3: 320.0, 4: 260.0, 7: 160.0, 8: 90.0, 10: 520.0, 13: 260.0, 15: 110.0, 16: 65.0, 17: 380.0}.get(kind, 90.0)
        if absf(dx) <= reach and cooldown <= 0.0:
            var duration: float = {1: 0.60, 2: 1.0, 3: 0.9, 4: 7.5, 7: 0.7, 8: 0.65, 10: 0.6, 13: 0.7, 15: 0.45, 16: 0.65, 17: 0.8}.get(kind, 0.7)
            robot["windup"] = duration
            robot["max_windup"] = duration
        elif kind == 2:
            if absf(dx) < 350.0: x -= direction * 95.0 * delta
        elif kind == 10 and absf(dx) < 180.0:
            x -= direction * 65.0 * delta
        elif absf(dx) > (195.0 if kind == 4 else 70.0):
            x += direction * (90.0 if kind in [1, 7] else 60.0) * delta
        robot["x"] = clampf(x, 90.0, game.W - 90.0)
    robot["cooldown"] = cooldown
    return true

func update_effects(game: Node, delta: float) -> void:
    var revision: int = game.room_revision
    for i in range(shots.size() - 1, -1, -1):
        var shot: Dictionary = shots[i]
        shot["pos"] = Vector2(shot["pos"]) + Vector2(shot["vel"]) * delta
        var p: Vector2 = shot["pos"]
        if p.distance_to(game.hero + Vector2(0, -45)) < 23.0:
            shots.remove_at(i)
            game.apply_damage(p.x)
            if game.room_revision != revision or game.mode != "play": return
        elif p.x < 0.0 or p.x > game.W or p.y < 0.0 or p.y > game.FLOOR:
            shots.remove_at(i)
    var in_smoke := false
    for i in range(clouds.size() - 1, -1, -1):
        var cloud: Dictionary = clouds[i]
        cloud["remaining"] = float(cloud["remaining"]) - delta
        if float(cloud["remaining"]) <= 0.0:
            clouds.remove_at(i)
        elif absf(game.hero.x - float(cloud["x"])) < float(cloud["radius"]) and game.hero.y > game.FLOOR - 145.0:
            in_smoke = true
    if in_smoke:
        choke_timer -= delta
        if choke_timer <= 0.0:
            game.apply_damage(game.hero.x, 5, true)
            if game.room_revision != revision or game.mode != "play": return
            choke_timer = 1.0
    else:
        choke_timer = 0.0
    for i in range(boxes.size() - 1, -1, -1):
        var box: Dictionary = boxes[i]
        box["vy"] = float(box["vy"]) + 850.0 * delta
        box["y"] = float(box["y"]) + float(box["vy"]) * delta
        var size := float(box["size"])
        if absf(game.hero.x - float(box["x"])) < size * 0.5 + 12.0 and absf(game.hero.y - 45.0 - float(box["y"])) < size * 0.5 + 35.0:
            boxes.remove_at(i)
            game.apply_damage(float(box["x"]))
            if game.room_revision != revision or game.mode != "play": return
        elif float(box["y"]) >= game.FLOOR - size * 0.5:
            boxes.remove_at(i)

func draw_robot(game: CanvasItem, robot: Dictionary, floor_y: float, time: float) -> void:
    if is_hidden(robot):
        var x := float(robot.get("x", 0.0))
        game.draw_arc(Vector2(x, floor_y - 2.0), 22.0, PI, TAU, 16, Color("d59d6c"), 3.0)
        for i in range(3):
            game.draw_circle(Vector2(x + (i - 1) * 10.0, floor_y - 5.0 - absf(sin(time * 8.0 + i)) * 7.0), 2.5, Color("c59a78"))


    var kind := int(robot.get("type", -1))
    var x := float(robot.get("x", 0.0))
    var facing := float(robot.get("facing", 1.0))
    var windup := float(robot.get("windup", 0.0))
    var strike := clampf(float(robot.get("strike", 0.0)) / 0.25, 0.0, 1.0)
    if kind == 1 and (windup > 0.0 or strike > 0.0):
        var center := Vector2(x + facing * 30.0, floor_y - 42.0)
        for i in range(4):
            var angle := time * 9.0 + i * TAU / 4.0
            var tip := center + Vector2(cos(angle), sin(angle)) * 12.0
            game.draw_line(tip, tip + Vector2(cos(angle), sin(angle)) * 6.0, Color("ffc682", 0.8), 2.0)
    elif kind == 3 and windup > 0.0:
        for i in range(3):
            game.draw_circle(Vector2(x + facing * (22 + i * 8), floor_y - 48 - i * 4), 4 + i, Color(0.62, 0.67, 0.65, 0.3))
    elif kind == 4 and windup > 0.0:
        var progress := clampf(1.0 - windup / 7.5, 0.0, 1.0)
        var center := Vector2(x + facing * 28.0, floor_y - 52.0)
        game.draw_arc(center, 12 + progress * 8, -PI / 2, -PI / 2 + TAU * progress, 24, Color("ffc778"), 3.0)
        game.draw_circle(center, 3.0 + progress * 3.0, Color("ffac60", 0.65))
    elif kind == 4 and strike > 0.0:
        var start := Vector2(x + facing * 32.0, floor_y - 52.0)
        game.draw_line(start, start + Vector2(facing * 225.0, 0), Color(1.0, 0.76, 0.36, strike * 0.65), 5.0)
    elif kind == 7 and bool(robot.get("attached", false)):
        var center := Vector2(x, floor_y - 70)
        for i in range(3):
            var offset := Vector2(sin(time * 13.0 + i * 2.0) * 16.0, -float(i) * 5.0)
            game.draw_circle(center + offset, 2.0, Color("ffe096", 0.8))
    elif kind == 8:
        var strength := 0.25 + 0.1 * absf(sin(time * 5.0))
        for i in range(2):
            game.draw_arc(Vector2(x, floor_y - 42), 26 + i * 12 + fposmod(time * 12.0, 10.0), -PI * 0.65, PI * 0.65, 24, Color(0.30, 0.83, 0.92, strength), 2.0)
    elif kind == 16:
        var hook := Vector2(x, floor_y - 85.0 if bool(robot.get("attached", false)) else floor_y - 100.0)
        game.draw_line(Vector2(x, floor_y - 140.0), hook, Color("b4c8c9"), 2.0)
        game.draw_arc(hook, 7.0, 0.0, PI, 12, Color("ffc078"), 3.0)
        if bool(robot.get("attached", false)):
            game.txt("БЛОК: ОСВОБОДИТЬСЯ", Vector2(x - 85.0, floor_y - 165.0), 12, Color("ffe2aa"))

func draw(game: CanvasItem, floor_y: float, time: float) -> void:
    for shot in shots:
        var p: Vector2 = shot["pos"]
        game.draw_circle(p, 12.0, Color(0.22, 0.78, 1.0, 0.25))
        game.draw_circle(p, 6.0, Color("8befff"))
        game.draw_arc(p, 10.0, time * 7.0, time * 7.0 + PI * 1.4, 12, Color("d9ffff"), 2.0)
    for press in presses:
        var t := clampf(float(press.get("press_elapsed", 0.0)) / 15.0, 0.0, 1.0)
        var inset := 350.0 * t
        for x in [inset, 960.0 - inset]:
            game.draw_rect(Rect2(x - 10.0, floor_y - 240.0, 20.0, 240.0), Color("46545c"))
            game.draw_line(Vector2(x, floor_y - 240.0), Vector2(x, floor_y), Color("ffc06c"), 3.0)
        game.draw_rect(Rect2(inset, floor_y - 255.0 + 130.0 * t, 960.0 - 2.0 * inset, 15.0), Color("6b7880"))
        game.txt("ПРЕСС: %d С" % ceili(15.0 - float(press.get("press_elapsed", 0.0))), Vector2(410.0, floor_y - 275.0 + 130.0 * t), 17, Color("ffbe79"))
    for cloud in clouds:
        var x := float(cloud["x"])
        for i in range(7):
            var pos := Vector2(x + (i - 3) * 25.0, floor_y - 48.0 - float(i % 3) * 20.0 + sin(time * 3 + i) * 5)
            game.draw_circle(pos, 38.0, Color(0.32, 0.37, 0.38, 0.35))
    for box in boxes:
        var size := float(box["size"])
        var rect := Rect2(Vector2(float(box["x"]), float(box["y"])) - Vector2.ONE * size * 0.5, Vector2.ONE * size)
        game.draw_rect(rect, Color("705b48"))
        game.draw_rect(rect, Color("d2a978"), false, 2.0)
        game.draw_line(rect.position, rect.end, Color("b18a64"), 2.0)
        game.draw_line(rect.position + Vector2(size, 0), rect.position + Vector2(0, size), Color("b18a64"), 2.0)
