extends "res://scripts/main.gd"
## Separate mode: no campaign save is written or loaded.
const Profile = preload("res://scripts/endless_profile.gd")
var profile: Dictionary = {"bolts":0, "health":0, "damage":0, "supplies":0, "best_room":0}
var endless_room := 1
var bosses_defeated := 0
var total_enemies := 1
var defeated_in_room := 0
var next_stage_room := 0
var previous_stage_room := -1
var spawned_max_hp := 1
var run_over := false
var reward_message := ""
var additional_enemies: Array[Dictionary] = []

func _ready() -> void:
    super._ready()
    # Read the shared settings only; the campaign file is never written here.
    var settings := ConfigFile.new()
    if settings.load("user://deadworkshop_alpha_2_6_50_rooms.cfg") == OK:
        difficulty = clampi(int(settings.get_value("progress", "difficulty", 1)), 0, 2)
    if options.difficulty >= 0: difficulty = options.difficulty
    start_endless()

func is_endless_mode() -> bool:
    return true
func room_display_number() -> int:
    return endless_room
func room_intro_text() -> String:
    return "КОМНАТА %d — %s" % [endless_room, NAMES[sector_index()]]
func branch_destination(_index: int) -> int:
    return -1
func previous_corridor_room(_index: int) -> int:
    return -1
func next_corridor_room(_index: int) -> int:
    return next_stage_room
func previous_visual_room(_index: int) -> int:
    return previous_stage_room
func implant_level(key: String) -> int:
    return int(profile.get("implant_" + key, 0))
func max_health() -> int:
    return super.max_health() + int(profile.get("health", 0)) * 20
func enemy_max_health() -> int:
    return maxi(1, ceili(spawned_max_hp * 1.5) if not boss_active and enemy_type in FactoryEnemies.TANK else spawned_max_hp)
func save_game() -> void:
    if Profile.save_profile(profile) != OK:
        push_warning("Could not save endless profile")
func load_game() -> void:
    profile = Profile.load_profile()

func start_endless() -> void:
    profile = Profile.load_profile()
    endless_room = 1
    bosses_defeated = 0
    kills = 0
    deaths = 0
    room = 0
    defeated_rooms.clear()
    explored_sectors.clear()
    looted_ids.clear()
    earned_boss_rewards.assign([0, 1, 2, 3, 4])
    upgrades = 5
    legacy_arm = false
    weapon_index = -1
    energy = max_energy()
    energy_recovery_delay = 0.0
    weapon_special_cooldowns = [0.0, 0.0, 0.0, 0.0, 0.0]
    health = max_health()
    med_potions = 3 + int(profile.get("supplies", 0))
    repair_kits = 2
    paused = false
    map_visible = false
    inventory_visible = false
    run_over = false
    mode = "play"
    room = roll_room(endless_room)
    previous_stage_room = -1
    next_stage_room = roll_room(endless_room + 1)
    enter_endless_room()

func roll_room(number: int) -> int:
    var zone := rng.randi_range(0, 4)
    return zone * 10 + (9 if number % 10 == 0 else rng.randi_range(0, 8))

func enter_endless_room() -> void:
    defeated_rooms.clear()
    looted_ids.clear()
    total_enemies = 1 if endless_room % 10 == 0 else rng.randi_range(1, 4)
    defeated_in_room = 0
    super.enter_room()
    # One primary robot uses the campaign AI; up to three more fight simultaneously.
    turrets.clear()
    loot_items.clear()
    enemy_alive = true
    boss_active = endless_room % 10 == 0
    setup_enemy()
    additional_enemies.clear()
    for i in range(total_enemies - 1):
        var positions := [480.0, 590.0, 825.0]
        var next_type: int = ACTIVE_ENEMIES[rng.randi_range(0, ACTIVE_ENEMIES.size() - 1)]
        additional_enemies.append({"x":positions[i], "hp":ceili(spawned_max_hp * 1.5) if next_type in FactoryEnemies.TANK else spawned_max_hp, "type":next_type, "cooldown":1.2 + i * 0.45, "windup":0.0, "stagger":0.0, "facing":-1.0, "flash":0.0})
    notice_text = "ВРАГОВ: %d • БОССОВ: %d" % [total_enemies, bosses_defeated]
    notice_time = 2.5
    profile["best_room"] = maxi(int(profile.get("best_room", 0)), endless_room)
    save_game()

func setup_enemy() -> void:
    enemy_alive = true
    var enemy_pool: Array = LEGACY_BOSS_PROJECTILE_TYPES if boss_active else ACTIVE_ENEMIES
    enemy_type = enemy_pool[rng.randi_range(0, enemy_pool.size() - 1)]
    var base_hp := (500.0 if boss_active else 100.0) * pow(1.25, bosses_defeated)
    spawned_max_hp = ceili(float(base_hp) * [1.0, 1.5, 2.0][difficulty])
    enemy_hp = enemy_max_health()
    enemy_x = 745.0 if boss_active else 700.0
    enemy_state = "patrol"
    enemy_attack_timer = 0.0
    enemy_attack_cooldown = 1.4
    enemy_stagger = 0.0
    enemy_recovery = 0.0
    projectile_pending = false
    enemy_strike_pending = false
    enemy_burst_left = 0
    enemy_projectiles.clear()
    projectile_directions.clear()
    shot_types.clear()
    enemy_flash = 0.0

func move_corridor(direction: int) -> bool:
    if direction != 1 or enemy_alive or not turrets.is_empty() or run_over: return false
    var old_pos := hero
    var old_velocity := vel
    var old_camera := camera_x
    endless_room += 1
    previous_stage_room = room
    room = next_stage_room
    next_stage_room = roll_room(endless_room + 1)
    enter_endless_room()
    hero = Vector2(old_pos.x - W, old_pos.y)
    vel = old_velocity
    camera_x = old_camera - W
    return true

func group_has(types: Array) -> bool:
    for unit in additional_enemies:
        if unit["type"] in types and unit["hp"] > 0: return true
    return super.group_has(types)

func repair_group() -> void:
    super.repair_group()
    for unit in additional_enemies:
        var cap := ceili(spawned_max_hp*1.5) if unit["type"] in FactoryEnemies.TANK else spawned_max_hp
        if unit["hp"] > 0: unit["hp"] = mini(cap,unit["hp"]+6)

func update_regular_enemy(delta: float) -> void:
    super.update_regular_enemy(delta if enemy_type in factory_specials.TYPES else delta * (1.0 + minf(0.35, float(bosses_defeated) * 0.025)))
func update_guardian(delta: float) -> void:
    super.update_guardian(delta)
func scaled_boss_damage(amount: int) -> int:
    return ceili(float(amount) * pow(1.25, bosses_defeated))

func damage_enemy(amount: int) -> void:
    if not enemy_alive or run_over: return
    if boss_active and not beast_bosses.can_damage(boss_identity()): return
    if not boss_active and not factory_specials.can_damage(primary_special): return
    var total_damage := amount + int(profile.get("damage", 0))
    play_sfx(sfx_robot_impact)
    enemy_hp -= total_damage
    enemy_stagger = 0.16 if not boss_active else 0.07
    enemy_dodge_timer = 0.0
    if not boss_active:
        enemy_attack_timer = 0.0
        projectile_pending = false
        enemy_burst_left = 0
        enemy_strike_pending = false
        enemy_recovery = 0.28
    enemy_last_hit = elapsed
    damage_numbers.append({"x":enemy_x, "y":FLOOR - 120, "t":0.75, "text":"-%d" % total_damage})
    for i in range(5):
        debris_particles.append({"p":Vector2(enemy_x,FLOOR-55), "v":Vector2(rng.randf_range(-95,95),rng.randf_range(-145,-40)), "t":rng.randf_range(0.25,0.65)})
    enemy_flash = 0.2
    if boss_active: boss_flash = 0.23
    if enemy_hp > 0: return
    if not boss_active: factory_specials.remove_robot(primary_special)
    kills += 1
    defeated_in_room += 1
    defeat_fx = 0.55
    defeat_x = enemy_x
    enemy_projectiles.clear()
    projectile_directions.clear()
    shot_types.clear()
    boss_shockwaves.clear()
    boss_mines.clear()
    boss_traps.clear()
    if boss_active:
        enemy_alive = false
        bosses_defeated += 1
        var earned := rng.randi_range(1, 3)
        profile["bolts"] = int(profile.get("bolts", 0)) + earned
        reward_message = "БОСС ПОВЕРЖЕН: +%d БОЛТОВ" % earned
        notice_text = reward_message
        notice_time = 4.0
        save_game()
    elif not additional_enemies.is_empty():
        var next: Dictionary = additional_enemies.pop_front()
        enemy_alive = true
        enemy_x = float(next["x"])
        enemy_hp = int(next["hp"])
        primary_special = next
        primary_special["primary"] = true
        enemy_type = int(next["type"])
        enemy_direction = float(next["facing"])
        enemy_attack_cooldown = float(next["cooldown"])
        enemy_attack_timer = float(next["windup"])
        enemy_stagger = float(next["stagger"])
        enemy_recovery = 0.0
        enemy_strike_pending = enemy_attack_timer > 0.0
        projectile_pending = false
        notice_text = "ОСТАЛОСЬ РОБОТОВ: %d" % (total_enemies - defeated_in_room)
        notice_time = 1.5
    else:
        enemy_alive = false
        notice_text = "УЧАСТОК ЗАЧИЩЕН"
        notice_time = 1.5

# Apply the purchased damage upgrade to every damageable machine, including turrets.
func hit_turret(index: int, damage: int) -> void:
    super.hit_turret(index, damage + int(profile.get("damage", 0)))

func damage_additional(index: int, amount: int) -> void:
    if index < 0 or index >= additional_enemies.size(): return
    var robot: Dictionary = additional_enemies[index]
    if not factory_specials.can_damage(robot): return
    play_sfx(sfx_robot_impact)
    var damage := amount + int(profile.get("damage", 0))
    robot["hp"] = int(robot["hp"]) - damage
    robot["stagger"] = 0.18
    robot["windup"] = 0.0
    robot["flash"] = 0.18
    damage_numbers.append({"x":float(robot["x"]), "y":FLOOR - 120, "t":0.75, "text":"-%d" % damage})
    if int(robot["hp"]) <= 0:
        factory_specials.remove_robot(robot)
        kills += 1
        defeated_in_room += 1
        for n in range(5):
            debris_particles.append({"p":Vector2(float(robot["x"]), FLOOR-55), "v":Vector2(rng.randf_range(-95,95),rng.randf_range(-145,-40)), "t":rng.randf_range(0.25,0.65)})
        additional_enemies.remove_at(index)
        notice_text = "ОСТАЛОСЬ РОБОТОВ: %d" % (total_enemies - defeated_in_room)
        notice_time = 1.5

func damage_additional_in_range(reach: float, area: bool, amount: int) -> void:
    if hero.y <= FLOOR - 125.0: return
    for i in range(additional_enemies.size() - 1, -1, -1):
        var dx: float = float(additional_enemies[i]["x"]) - hero.x
        if weapon_target_in_range(dx, reach, area): damage_additional(i, amount)

func resolve_octagon_hit() -> void:
    if attack_weapon_index < 0:
        var burst := combo_step == 2
        var reach := 106.0 if burst else (98.0 if has_cyber_arm() else 84.0)
        var amount := attack_damage(10 if current_charged else 5)
        damage_additional_in_range(reach, burst, amount)
    super.resolve_octagon_hit()

func resolve_weapon_hit() -> void:
    var data := WeaponCatalog.get_weapon(attack_weapon_index)
    if not data.is_empty() and attack_weapon_index != 4:
        var special := current_charged
        var area := (special and str(data["special_type"]) == "area") or (not special and str(data["id"]) == "hammer")
        var reach := float(data["special_radius"]) if special and area else float(data["special_range"]) if special else float(data["reach"])
        var amount := attack_damage(int(data["special_damage"]) if special else int(data["damage"]))
        damage_additional_in_range(reach, area, amount)
    super.resolve_weapon_hit()

func damage_dash_targets(from_x: float, to_x: float) -> void:
    if hero.y > FLOOR - 130.0:
        var lo := minf(from_x, to_x) - 35.0
        var hi := maxf(from_x, to_x) + 35.0
        for i in range(additional_enemies.size() - 1, -1, -1):
            var robot: Dictionary = additional_enemies[i]
            if not robot.has("dash_id"):
                robot["dash_id"] = rng.randi()
            var key := "robot_" + str(robot["dash_id"])
            var x := float(robot["x"])
            if not dash_hit_ids.has(key) and x >= lo and x <= hi and factory_specials.can_damage(robot):
                dash_hit_ids[key] = true
                damage_additional(i, 20)
    super.damage_dash_targets(from_x, to_x)

func use_pulse() -> void:
    if mode != "play" or paused or map_visible or inventory_visible or not has_implant("back", 1) or pulse_cooldown > 0.0: return
    for i in range(additional_enemies.size() - 1, -1, -1):
        if pulse_hits_point(Vector2(float(additional_enemies[i]["x"]), FLOOR - 48)):
            damage_additional(i, pulse_damage())
    super.use_pulse()

func magnetize_enemies(impact_x: float) -> int:
    var count := super.magnetize_enemies(impact_x)
    for robot in additional_enemies:
        var old_x := float(robot["x"])
        if absf(old_x - impact_x) <= 150.0:
            var new_x := clampf(move_toward(old_x, hero.x, 70.0), 90.0, 900.0)
            if absf(new_x - old_x) > 0.01:
                robot["x"] = new_x
                count += 1
    return count

func incoming_damage_value() -> int:
    return ceili(float(super.incoming_damage_value()) * pow(1.25, bosses_defeated))

func apply_disc_area(impact_x: float, base_damage: int, pulled: int, multiplier: float = 1.0) -> void:
    var amount := roundi(float(base_damage + 15 * pulled) * multiplier)
    if boss_active: beast_bosses.hit_minions(self, pulse_radius(), true, amount)
    for i in range(additional_enemies.size() - 1, -1, -1):
        if absf(float(additional_enemies[i]["x"]) - impact_x) <= 150.0:
            damage_additional(i, amount)
    if enemy_alive and absf(enemy_x - impact_x) <= 150.0:
        damage_enemy(amount)

func update_player_discs(delta: float) -> void:
    for i in range(player_discs.size() - 1, -1, -1):
        var disc: Dictionary = player_discs[i]
        var old_pos: Vector2 = disc["pos"]
        var direction := float(disc["dir"])
        var step := minf(480.0 * delta, float(disc["remaining"]))
        var nearest := step + 21.0
        var target := -2 # -2 miss, -1 primary, nonnegative additional robot
        if absf(old_pos.y - (FLOOR - 50.0)) < 48.0:
            if enemy_alive:
                var distance := (enemy_x - old_pos.x) * direction
                if distance >= 0.0 and distance <= step + 20.0:
                    nearest = distance
                    target = -1
            for j in range(additional_enemies.size()):
                var distance := (float(additional_enemies[j]["x"]) - old_pos.x) * direction
                if distance >= 0.0 and distance <= step + 20.0 and distance < nearest:
                    nearest = distance
                    target = j
        if target != -2:
            player_discs.remove_at(i)
            var impact_x := enemy_x if target == -1 else float(additional_enemies[target]["x"])
            var bonus := magnetize_enemies(impact_x)
            apply_disc_area(impact_x, int(disc["damage"]), bonus, float(disc.get("multiplier", 1.0)))
            continue
        disc["pos"] = old_pos + Vector2(direction * step, 0)
        disc["remaining"] = float(disc["remaining"]) - step
        if float(disc["remaining"]) <= 0.0 or float(disc["pos"].x) < 0.0 or float(disc["pos"].x) > W:
            player_discs.remove_at(i)
        else:
            player_discs[i] = disc

func _physics_process(delta: float) -> void:
    var was_hitstop := combat_hitstop > 0.0
    super._physics_process(delta)
    if mode != "play" or paused or map_visible or inventory_visible or run_over or was_hitstop: return
    var difficulty_factor := 1.0 + minf(0.35, float(bosses_defeated) * 0.025)
    for robot in additional_enemies:
        if factory_specials.update_robot(self, robot, delta):
            robot["flash"] = maxf(0.0, float(robot["flash"]) - delta)
            if mode != "play": return
            continue
        robot["flash"] = maxf(0.0, float(robot["flash"]) - delta)
        robot["strike"] = maxf(0.0, float(robot.get("strike",0)) - delta)
        robot["dodge_cd"] = maxf(0.0, float(robot.get("dodge_cd", 0.0)) - delta)
        robot["dodge"] = maxf(0.0, float(robot.get("dodge", 0.0)) - delta)
        if float(robot["dodge"]) > 0.0:
            robot["x"] = clampf(float(robot["x"]) + float(robot.get("dodge_dir", 1.0)) * 165.0 * delta, 90.0, 900.0)
            continue
        if difficulty >= 1 and float(robot["dodge_cd"]) <= 0.0 and attack_time > attack_duration * 0.65 and absf(hero.x - float(robot["x"])) < 155.0 and float(robot["windup"]) <= 0.0:
            robot["dodge_cd"] = 2.8 if difficulty == 1 else 1.8
            if rng.randf() < (0.35 if difficulty == 1 else 0.65):
                robot["dodge_dir"] = -1.0 if hero.x > float(robot["x"]) else 1.0
                robot["dodge"] = 0.28
                continue
        robot["stagger"] = maxf(0.0, float(robot["stagger"]) - delta)
        if float(robot["stagger"]) > 0.0:
            robot["dog_lunge"] = 0.0
            continue
        if int(robot["type"]) == 2 and float(robot.get("dog_lunge", 0.0)) > 0.0:
            robot["dog_lunge"] = maxf(0.0, float(robot["dog_lunge"]) - delta)
            robot["x"] = clampf(float(robot["x"]) + float(robot["facing"]) * 240.0 * delta, 90.0, 900.0)
            if not bool(robot.get("dog_hit", false)) and absf(hero.x - float(robot["x"])) < 60.0 and hero.y > FLOOR - 105.0:
                robot["dog_hit"] = true
                apply_damage(float(robot["x"]))
                if mode != "play": return
            continue
        var spec: Array = FactoryEnemies.get_data(int(robot["type"]))
        var dx: float = hero.x - float(robot["x"])
        if float(robot["windup"]) > 0.0:
            robot["windup"] = maxf(0.0, float(robot["windup"]) - delta * difficulty_factor)
            if float(robot["windup"]) <= 0.0:
                arsenal.fire(int(robot["type"]),robot["x"],robot["facing"],hero.x)
                robot["strike"] = .25
                robot["cooldown"] = float(spec[1])
            continue
        robot["cooldown"] = maxf(0.0, float(robot["cooldown"]) - delta * difficulty_factor)
        if absf(dx) < float(spec[5]):
            if absf(dx) > 4.0: robot["facing"] = signf(dx)
            if absf(dx) < float(spec[3]) and float(robot["cooldown"]) <= 0.0:
                robot["windup"] = float(spec[0])
                robot["ranged_attack"] = int(spec[6]) > 0 and not (int(robot["type"]) in [22, 23] and absf(dx) < 95.0)
            elif absf(dx) > (160.0 if int(spec[6]) > 0 else 65.0):
                robot["x"] = clampf(float(robot["x"]) + float(robot["facing"]) * float(spec[2]) * difficulty_factor * delta, 90.0, 900.0)

func draw_additional_enemies() -> void:
    for robot in additional_enemies:
        if factory_specials.is_hidden(robot):
            factory_specials.draw_robot(self, robot, FLOOR, elapsed)
            continue
        var kind := int(robot["type"])
        var windup := clampf(1.0 - float(robot["windup"]) / float(robot.get("max_windup", FactoryEnemies.get_data(kind)[0])), 0.0, 1.0) if float(robot["windup"]) > 0.0 else 0.0
        var frame := 2 if float(robot["windup"]) > 0.0 else int(elapsed * 6.0) % 2
        if float(robot.get("strike", 0.0)) > 0.0 or bool(robot.get("attached", false)): frame = 3
        var x := float(robot["x"])
        var enemy_altitude := 70.0 if kind in FactoryEnemies.AIR else 0.0
        if kind == 2 and float(robot.get("dog_lunge", 0.0)) > 0.0:
            enemy_altitude = sin((1.0 - float(robot["dog_lunge"]) / 0.26) * PI) * 45.0
        if kind == 13 and float(robot.get("lunge", 0.0)) > 0.0:
            enemy_altitude = sin((0.65 - float(robot["lunge"])) / 0.65 * PI) * 65.0
        CombatVisuals.enemy(self, enemy_combat_atlas, kind, frame, Vector2(x, FLOOR - enemy_altitude), elapsed, float(robot["facing"]), false, float(robot["flash"]), windup, clampf(float(robot.get("strike", 0.0)) / 0.25, 0.0, 1.0), 0.0, world_draw_transform)
        factory_specials.draw_robot(self, robot, FLOOR, elapsed)
        var bar_y := FLOOR - (142.0 if kind in FactoryEnemies.AIR else 104.0)
        draw_rect(Rect2(x - 25, bar_y, 50, 5), Color("242b32"))
        draw_rect(Rect2(x - 25, bar_y, 50.0 * float(robot["hp"]) / maxf(1.0, float(spawned_max_hp) * (1.5 if kind in FactoryEnemies.TANK else 1.0)), 5), Color("ef7950"))

func apply_damage(source_x: float, damage_override: int = -1, ignore_guard: bool = false) -> void:
    if run_over: return
    var old_deaths := deaths
    super.apply_damage(source_x, damage_override, ignore_guard)
    if deaths > old_deaths:
        run_over = true
        mode = "endless_game_over"
        paused = false
        profile["best_room"] = maxi(int(profile.get("best_room", 0)), endless_room)
        save_game()

func _process(delta: float) -> void:
    if mode == "menu":
        get_tree().change_scene_to_file("res://main.tscn")
        return
    super._process(delta)

func _input(event: InputEvent) -> void:
    if mode == "endless_game_over":
        if event is InputEventScreenTouch and event.pressed:
            var p: Vector2 = event.position * Vector2(W, H) / get_viewport_rect().size
            if Rect2(250, 335, 210, 55).has_point(p): start_endless()
            elif Rect2(500, 335, 210, 55).has_point(p): get_tree().change_scene_to_file("res://main.tscn")
        elif event is InputEventKey and event.pressed and not event.echo:
            if event.keycode == KEY_ENTER: start_endless()
            elif event.keycode == KEY_ESCAPE: get_tree().change_scene_to_file("res://main.tscn")
        return
    super._input(event)

func draw_minimap(origin: Vector2) -> void:
    draw_rect(Rect2(origin.x - 7, origin.y - 7, 124, 83), Color(0.02, 0.05, 0.07, 0.92))
    txt("БЕСКОНЕЧНЫЙ", origin + Vector2(1, 10), 11, Color("aee9ff"))
    txt("БОССЫ: %d" % bosses_defeated, origin + Vector2(1, 30), 13)
    txt("БОЛТЫ: %d" % int(profile.get("bolts", 0)), origin + Vector2(1, 50), 13, Color("f5c993"))
func draw_world_map() -> void:
    draw_rect(Rect2(110, 110, 740, 300), Color("101b29", 0.98))
    draw_rect(Rect2(110, 110, 740, 300), Color("7299aa"), false, 2)
    txt("БЕСКОНЕЧНЫЙ МАРШРУТ", Vector2(150, 170), 27, Color("eac496"))
    txt("УЧАСТОК: %d   •   БОССЫ: %d" % [endless_room, bosses_defeated], Vector2(150, 220), 20)
    txt("СЛЕДУЮЩИЙ БОСС: %d" % (ceili(endless_room / 10.0) * 10), Vector2(150, 265), 20)
    txt("МАРШРУТ СОЗДАЁТСЯ СЛУЧАЙНО. КОСНИСЬ, ЧТОБЫ ЗАКРЫТЬ.", Vector2(150, 330), 16, Color("a6c4d0"))
func _draw() -> void:
    if mode != "endless_game_over":
        super._draw()
        return
    draw_rect(Rect2(0, 0, W, H), Color("0b1923"))
    draw_rect(Rect2(190, 110, 580, 300), Color("19313c"))
    draw_rect(Rect2(190, 110, 580, 300), Color("c29772"), false, 2)
    txt("ЗАБЕГ ЗАВЕРШЁН", Vector2(280, 175), 31, Color("edbc89"))
    txt("КОМНАТА: %d   •   БОССЫ: %d" % [endless_room, bosses_defeated], Vector2(260, 230), 21)
    txt("БОЛТЫ: %d   •   РЕКОРД: %d" % [int(profile.get("bolts", 0)), int(profile.get("best_room", 0))], Vector2(260, 270), 20, Color("a5d8d0"))
    draw_rect(Rect2(250, 335, 210, 55), Color("3a5d5d"))
    draw_rect(Rect2(500, 335, 210, 55), Color("3a5d5d"))
    txt("ЕЩЁ РАЗ", Vector2(290, 370), 20)
    txt("В МЕНЮ", Vector2(545, 370), 20)