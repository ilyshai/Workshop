extends RefCounted
const FX=preload("res://scripts/strike.gd")
const Visuals = preload("res://scripts/combat_visuals.gd")
## All boss timers use gameplay time and stop on pause.
var clock := 0.0
var primary := 1.3
var special := 5.0
var charge := 0.0
var charge_dir := -1.0
var charge_hit := false
var wall_hits := 0
var stunned := 0.0
var grip := false
var grip_tick := 2.0
var summoned := false
var minions: Array[Dictionary] = []
var boxes: Array[Dictionary] = []
var projectiles: Array[Dictionary] = []
var waves: Array[Dictionary] = []
var paw_left := 0
var ground_time := 0.0
var stomp := 0.0
var dive_warning := 0.0
var target_x := 0.0
var altitude := 0.0
var howl_time := 0.0
var land_time := 0.0
var grab_time := 0.0

func reset() -> void:
    clock = 0.0; primary = 1.3; special = 5.0; charge = 0.0
    charge_hit = false; wall_hits = 0; stunned = 0.0; grip = false
    grip_tick = 2.0; summoned = false; paw_left = 0
    ground_time = 0.0; stomp = 0.0; dive_warning = 0.0; altitude = 0.0
    howl_time = 0.0; land_time = 0.0; grab_time = 0.0
    minions.clear(); boxes.clear(); projectiles.clear(); waves.clear()

func can_damage(id: int) -> bool:
    return id != 4 or stunned > 0.0

func jump_pressed() -> void:
    if grip:
        grip = false
        grip_tick = 2.0
        special = 3.0

func hit(game: Node, amount: int, ignore_guard: bool = false) -> void:
    game.apply_damage(game.enemy_x, game.scaled_boss_damage(amount), ignore_guard)

func spawn_waves(x: float, damage: int) -> void:
    waves.append({"x":x, "v":-260.0, "damage":damage})
    waves.append({"x":x, "v":260.0, "damage":damage})

func hit_minions(game: Node, reach: float, area: bool, amount: int) -> void:
    if game.hero.y <= game.FLOOR - 125.0: return
    for i in range(minions.size() - 1, -1, -1):
        var dx: float = float(minions[i]["x"]) - game.hero.x
        if game.weapon_target_in_range(dx, reach, area):
            minions[i]["hp"] = int(minions[i]["hp"]) - amount
            if int(minions[i]["hp"]) <= 0: minions.remove_at(i)

func update(game: Node, delta: float) -> void:
    if not game.enemy_alive or not game.boss_active: return
    var id: int = game.boss_identity()
    var revision: int = game.room_revision
    clock += delta
    howl_time = maxf(0.0, howl_time - delta)
    land_time = maxf(0.0, land_time - delta)
    grab_time = maxf(0.0, grab_time - delta)
    if clock <= delta and id in [1, 3]: special = 10.0
    game.boss_telegraph = maxf(0.0, game.boss_telegraph - delta)
    game.boss_attack_fx = maxf(0.0, game.boss_attack_fx - delta)
    var dx: float = game.hero.x - game.enemy_x
    if id == 0 and not summoned and game.enemy_hp <= 50:
        summoned = true
        howl_time = 0.9
        for side in [-1, 1]:
            minions.append({"x":clampf(game.enemy_x + side * 95.0, 100, 860), "hp":100, "cooldown":1.0})
    for wolf in minions:
        wolf["cooldown"] = maxf(0.0, float(wolf["cooldown"]) - delta)
        var wolf_dx: float = game.hero.x - float(wolf["x"])
        if absf(wolf_dx) > 48.0: wolf["x"] = float(wolf["x"]) + signf(wolf_dx) * 110.0 * delta
        elif float(wolf["cooldown"]) <= 0.0 and game.hero.y > game.FLOOR - 90.0:
            game.apply_damage(float(wolf["x"]))
            wolf["cooldown"] = 1.8
            if game.room_revision != revision or game.mode != "play": return
    for i in range(boxes.size() - 1, -1, -1):
        var box: Dictionary = boxes[i]
        box["y"] = float(box["y"]) + 260.0 * delta
        if absf(game.hero.x - float(box["x"])) < 24.0 and absf(game.hero.y - 45.0 - float(box["y"])) < 42.0:
            boxes.remove_at(i)
            hit(game, 20)
            if game.room_revision != revision or game.mode != "play": return
        elif float(box["y"]) >= game.FLOOR - 16.0:
            boxes.remove_at(i)
    for i in range(projectiles.size() - 1, -1, -1):
        var shot: Dictionary = projectiles[i]
        shot["x"] = float(shot["x"]) + float(shot.get("vx", 0.0)) * delta
        shot["y"] = float(shot["y"]) + float(shot.get("vy", 0.0)) * delta
        if Vector2(float(shot["x"]), float(shot["y"])).distance_to(game.hero + Vector2(0, -45)) < 24:
            projectiles.remove_at(i)
            hit(game, int(shot.get("damage", 20)))
            if game.room_revision != revision or game.mode != "play": return
        elif float(shot["y"]) >= game.FLOOR - 6.0:
            projectiles.remove_at(i)
            if bool(shot.get("split", false)): spawn_waves(float(shot["x"]), 25)
        elif float(shot["x"]) < 0.0 or float(shot["x"]) > game.W:
            projectiles.remove_at(i)
    for i in range(waves.size() - 1, -1, -1):
        waves[i]["x"] = float(waves[i]["x"]) + float(waves[i]["v"]) * delta
        var x := float(waves[i]["x"])
        if absf(game.hero.x - x) < 24.0 and game.hero.y > game.FLOOR - 65.0:
            var damage := int(waves[i]["damage"])
            waves.remove_at(i)
            hit(game, damage)
            if game.room_revision != revision or game.mode != "play": return
        elif x < 0.0 or x > game.W: waves.remove_at(i)
    if id == 0 or id == 4:
        if id == 4 and stunned > 0.0:
            stunned = maxf(0.0, stunned - delta)
            game.boss_stun = stunned
            return
        if charge > 0.0:
            game.enemy_x = clampf(game.enemy_x + charge_dir * 430.0 * delta, 120.0, 840.0)
            charge = maxf(0.0, charge - delta)
            game.boss_charge_time = charge
            game.boss_charge_dir = charge_dir
            if not charge_hit and absf(game.hero.x - game.enemy_x) < 60.0 and game.hero.y > game.FLOOR - 100:
                charge_hit = true
                hit(game, 25)
                if game.room_revision != revision or game.mode != "play": return
            if id == 4 and (game.enemy_x <= 120.0 or game.enemy_x >= 840.0):
                wall_hits += 1
                charge = 0.0
                if wall_hits >= 5:
                    stunned = 10.0; game.boss_stun = 10.0; wall_hits = 0
                else: primary = 0.65
        else:
            primary -= delta
            if primary > 0.0 and primary < 0.65:
                game.boss_telegraph = primary
                game.boss_action = "dog_dash"
            if primary <= 0:
                charge_dir = signf(dx) if absf(dx) > 1 else -1.0
                charge = 3.0 if id == 4 else 1.1
                charge_hit = false
                primary = 2.0
        if id == 0:
            special -= delta
            if special <= 0:
                projectiles.append({"x":game.enemy_x, "y":game.FLOOR - 55.0, "vx":signf(dx) * 260.0, "vy":0.0, "damage":20})
                special = 5.0
    elif id == 1:
        special -= delta
        if special <= 0:
            boxes.append({"x":game.hero.x, "y":game.FLOOR - 300.0})
            special = 10.0
        if grip:
            game.hero.x = clampf(game.enemy_x + signf(dx) * 45.0, 30, game.W - 30)
            grip_tick -= delta
            if grip_tick <= 0:
                hit(game, 25, true)
                grip_tick += 2.0
        else:
            primary -= delta
            if absf(dx) < 100 and primary <= 0:
                grip = true; grip_tick = 2.0; primary = 2.0
            elif absf(dx) > 80:
                game.enemy_x = clampf(game.enemy_x + signf(dx) * 42.0 * delta, 120, 840)
    elif id == 2:
        special -= delta
        if dive_warning > 0.0:
            dive_warning -= delta
            if dive_warning <= 0.0:
                grab_time = 0.5
                if absf(game.hero.x - game.enemy_x) < 130 and not game.block_held and game.dash_time <= 0:
                    hit(game, 25)
                special = 7.0
        elif special <= 0:
            dive_warning = 1.2
            game.boss_telegraph = 1.2
            game.boss_action = "bear_grab"
        elif paw_left > 0:
            primary -= delta
            if primary <= 0:
                game.enemy_x = clampf(game.enemy_x + signf(dx) * 18.0, 120, 840)
                if absf(game.hero.x - game.enemy_x) < 115 and game.hero.y > game.FLOOR - 100: hit(game, 20)
                paw_left -= 1
                primary = 0.55 if paw_left > 0 else 2.2
                game.boss_attack_fx = 0.4
        else:
            primary -= delta
            if primary <= 0: paw_left = 3; primary = 0.5
    else:
        special -= delta
        if ground_time > 0:
            altitude = 0.0
            ground_time -= delta
            stomp -= delta
            if stomp <= 0:
                spawn_waves(game.enemy_x, 25)
                stomp = 1.35
                game.boss_attack_fx = 0.35
        elif dive_warning > 0:
            dive_warning -= delta
            if dive_warning <= 0:
                land_time = 0.45
                game.enemy_x = target_x
                if absf(game.hero.x - target_x) < 60.0 and game.hero.y > game.FLOOR - 115: hit(game, 40)
                ground_time = 4.2; stomp = 0.5; special = 10.0
        else:
            altitude = 105.0 + sin(clock * 2.0) * 14.0
            game.enemy_x = clampf(480.0 + sin(clock * 0.7) * 260.0, 130, 830)
            primary -= delta
            if primary <= 0:
                projectiles.append({"x":game.enemy_x, "y":game.FLOOR - altitude, "vx":0.0, "vy":220.0, "damage":20, "split":true})
                primary = 1.8
            if special <= 0:
                target_x = game.hero.x; dive_warning = 1.0
                game.boss_target_x = target_x; game.boss_action = "dragon_dive"; game.boss_telegraph = 1.0

# Pose selection is visual only; damage and attack timing remain in update().
func animation_frame(id: int, attack_fx: float) -> int:
    match id:
        0:
            if howl_time > 0.0: return 3
            if charge > 0.0: return 2
        1:
            if grip: return 3
            if primary < 0.55 and primary > 0.0: return 2
        2:
            if dive_warning > 0.0 or grab_time > 0.0: return 3
            if attack_fx > 0.0: return 2
        3:
            if land_time > 0.0: return 2
            if ground_time > 0.0: return 3 if attack_fx > 0.0 else 2
        4:
            if stunned > 0.0: return 3
            if charge > 0.0 or (primary > 0.0 and primary < 0.65): return 2
    return int(clock * (7.0 if id == 4 else 5.0)) % 2

func hint(id: int) -> String:
    match id:
        0: return "ВОЛК: УКЛОНЯЙСЯ ОТ ТАРАНА"
        1: return "НАЖМИ ПРЫЖОК, ЧТОБЫ ОСВОБОДИТЬСЯ" if grip else "СКОРПИОН: БЕРЕГИСЬ КОРОБОК"
        2: return "ДЕРЖИ БЛОК ИЛИ ИСПОЛЬЗУЙ РЫВОК" if dive_warning > 0 else "МЕДВЕДЬ: ТРИ УДАРА ЛАПОЙ"
        3: return "ПРЫГАЙ ЧЕРЕЗ ВОЛНУ" if ground_time > 0 else "ДРАКОН: СЛЕДИ ЗА СНАРЯДАМИ"
        _: return "ОЛЕНЬ ОГЛУШЁН: АТАКУЙ!" if stunned > 0 else "УДАРЫ О СТЕНУ: %d / 5" % wall_hits

func draw(game: CanvasItem, floor_y: float, time: float, texture: Texture2D, world: Transform2D) -> void:
    for wolf in minions:
        var x := float(wolf["x"])
        var facing := signf(game.hero.x - x)
        Visuals.enemy(game, texture, 6, 0, Vector2(x, floor_y), time, facing, false, 0, 0, 0, 0, world)
        game.draw_rect(Rect2(x - 23, floor_y - 95, 46 * maxf(0.0, float(wolf["hp"])) / 100.0, 4), Color("e97d54"))
    var face:int=1 if game.hero.x>game.enemy_x else -1
    var core=Vector2(game.enemy_x,floor_y-64)
    var id=game.boss_identity()
    for box in boxes:FX.cel(game,23,time*2,Vector2(box.x,box.y),Vector2(90,90))
    for shot in projectiles:
        var p=Vector2(shot.x,shot.y)
        if shot.get("split",false):FX.cel(game,28,time*2,p,Vector2(62,62))
        else:FX.cel(game,20,time*2,p,Vector2(72,73),shot.get("vx",face))
    for wave in waves:FX.cel(game,29,time*2,Vector2(wave.x,floor_y-7),Vector2(68,86),wave.v)
    if grip:FX.cel(game,21,time*1.6,game.hero-Vector2(0,55),Vector2(105,135),face)
    if howl_time>0:FX.cel(game,22,1.-howl_time/.9,core,Vector2.ONE*(260.-howl_time*220))
    if charge>0:
        FX.cel(game,24 if id==0 else 30,time*2,core+Vector2(charge_dir*60,0),Vector2(105,116),charge_dir)
    if id==2:
        if grab_time>0:FX.cel(game,26,1.-grab_time*2,core+Vector2(face*68,0),Vector2(140,126),face)
        elif game.boss_attack_fx>0:FX.cel(game,25,1.-game.boss_attack_fx/.4,core+Vector2(face*72,0),Vector2(146,129),face)
    if id==3 and land_time>0:FX.cel(game,27,time*2,core+Vector2(0,42),Vector2(150,146))
    if dive_warning > 0 and game.boss_identity() == 3:
        game.draw_rect(Rect2(target_x - 60, floor_y - 8, 120, 8), Color("f77e67", 0.8))
    var boss_id: int = game.boss_identity()
    if charge > 0.0 and boss_id in [0, 4]:
        for i in range(4):
            var trail := Vector2(game.enemy_x - charge_dir * (16 + i * 12), floor_y - 4 - i * 3)
            game.draw_circle(trail, 3 + i, Color("c49a79", 0.35 - i * 0.06))
    if boss_id == 4 and stunned > 0.0:
        for i in range(3):
            var angle := time * 4.0 + TAU * i / 3.0
            game.draw_circle(Vector2(game.enemy_x + cos(angle) * 24.0, floor_y - 155.0 + sin(angle) * 7.0), 3.0, Color("ffdf85"))
    if boss_id == 2 and dive_warning > 0.0:
        var alpha := 0.25 + 0.3 * absf(sin(time * 10.0))
        game.draw_rect(Rect2(game.enemy_x - 130, floor_y - 6, 260, 6), Color(1.0, 0.58, 0.30, alpha))
    if boss_id == 3 and altitude > 0.0:
        for i in range(3):
            var pos := Vector2(game.enemy_x + sin(time * 4.0 + i * 2.0) * 30, floor_y - altitude - 20 - i * 12)
            game.draw_circle(pos, 2 + i, Color("9defff", 0.55))
