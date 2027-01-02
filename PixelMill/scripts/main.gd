extends Node2D
# Android-friendly interactive vertical slice: eight connected sectors.
const W := 960.0
const H := 540.0
const FLOOR := 334.0
const CAMERA_ZOOM := 1.25
const HERO_VISUAL_SCALE := 0.75
var camera_x := 480.0
var world_draw_transform := Transform2D.IDENTITY
# Alpha 2.4: shared control grid for both drawing and touch hit testing.
# Keep all button center coordinates together to prevent visual/input drift.
var PAD_CENTER := Vector2(141, 460)
const PAD_LEFT := Vector2(91, 470)
const PAD_RIGHT := Vector2(191, 470)
var QUICK_HP := Vector2(275, 491)
var QUICK_REPAIR := Vector2(340, 491)
var QUICK_PARRY := Vector2(405, 491)
var SKILL_SHIELD := Vector2(515, 451)
var SKILL_DASH := Vector2(590, 451)
var SKILL_PULSE := Vector2(665, 451)
const SKILL_MINE := Vector2(740, 407)
var ACTION_JUMP := Vector2(788, 441)
var ACTION_ATTACK := Vector2(884, 483)

const CONTROL_NAMES := ["PAD_CENTER", "QUICK_HP", "QUICK_REPAIR", "QUICK_PARRY", "SKILL_SHIELD", "SKILL_DASH", "SKILL_PULSE", "ACTION_JUMP", "ACTION_ATTACK"]
const CONTROL_RADII := [78.0, 26.0, 26.0, 26.0, 26.0, 30.0, 30.0, 41.0, 47.0]
var control_scale := 1.0
var control_drag := -1
var control_drag_touch := -1

func hit_control(p: Vector2, center: Vector2, radius: float) -> bool:
    return p.distance_squared_to(center) <= radius * radius * control_scale * control_scale

func save_controls() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("controls", "scale", control_scale)
    for key in CONTROL_NAMES: cfg.set_value("controls", key, get(key))
    cfg.save("user://deadworkshop_controls.cfg")

func load_controls() -> void:
    var cfg := ConfigFile.new()
    if cfg.load("user://deadworkshop_controls.cfg") != OK: return
    control_scale = clampf(float(cfg.get_value("controls", "scale", 1.0)), 0.8, 1.2)
    for key in CONTROL_NAMES:
        var value: Variant = cfg.get_value("controls", key, get(key))
        if value is Vector2:
            set(key, Vector2(clampf(value.x, 40, W - 40), clampf(value.y, 285, H - 35)))

func edit_controls_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        var point: Vector2 = event.position * Vector2(W, H) / get_viewport_rect().size
        if not event.pressed:
            if event.index == control_drag_touch: control_drag = -1; control_drag_touch = -1; save_controls()
        elif Rect2(750, 25, 175, 48).has_point(point):
            save_controls(); mode = "settings"
        elif Rect2(520, 25, 205, 48).has_point(point):
            control_scale = 1.0 if control_scale >= 1.15 else 1.2 if control_scale >= 0.95 else 1.0
            save_controls()
        elif Rect2(300, 25, 200, 48).has_point(point):
            control_scale = 0.8; save_controls()
        else:
            for i in range(CONTROL_NAMES.size() - 1, -1, -1):
                if hit_control(point, get(CONTROL_NAMES[i]), CONTROL_RADII[i] + 8.0):
                    control_drag = i; control_drag_touch = event.index; break
        queue_redraw()
    elif event is InputEventScreenDrag and event.index == control_drag_touch and control_drag >= 0:
        var point: Vector2 = event.position * Vector2(W, H) / get_viewport_rect().size
        set(CONTROL_NAMES[control_drag], Vector2(clampf(point.x, 60.0, W - 60.0), clampf(point.y, 290.0, H - 45.0)))
        queue_redraw()
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        save_controls(); mode = "settings"; queue_redraw()

const PowerLineHazard = preload("res://scripts/power_line_hazard.gd")
const WeaponCatalog = preload("res://scripts/weapon_catalog.gd")
const RoomGateVisual = preload("res://scripts/room_gate_visual.gd")
const WalkAnimation = preload("res://scripts/walk_animation.gd")
const GroundDetails = preload("res://scripts/ground_details.gd")
const EnvironmentLayers = preload("res://scripts/environment_layers.gd")
const LocationArt103 = preload("res://scripts/location_art_103.gd")
const YardBackdrop104 = preload("res://scripts/yard_backdrop_104.gd")
const YardFloor105 = preload("res://scripts/yard_floor_105.gd")
const UI_FONT: Font = preload("res://fonts/OpenSans-CondBold.ttf")
const Backdrops = preload("res://scripts/cinematic_backdrops.gd")
const NAMES := Backdrops.TITLES
const SurvivorStory = preload("res://scripts/survivor_story.gd")
const HeroMotionState = preload("res://scripts/hero_motion_state.gd")
const Atmosphere = preload("res://scripts/atmosphere_91.gd")
const CameraDirector = preload("res://scripts/camera_director_91.gd")
const GameOptions = preload("res://scripts/game_options_91.gd")
var options = GameOptions.new()
var camera_director = CameraDirector.new()
var settings_from_pause := false
var settings_selection := 0
var pause_selection := 0
var story_prompt_alpha := 0.0
var story_prompt_label := ""
const PAUSE_BUTTONS := [Rect2(315, 190, 330, 42), Rect2(315, 240, 330, 42), Rect2(315, 290, 330, 42), Rect2(315, 340, 330, 42)]
const OpeningPlayer = preload("res://scripts/opening_player.gd")
const CombatVisuals = preload("res://scripts/combat_visuals.gd")
const AnimationFX = preload("res://scripts/animation_fx.gd")
const FactoryEnemies = preload("res://scripts/factory_enemies.gd")
var beast_bosses = preload("res://scripts/beast_bosses.gd").new()
const Brass = preload("res://scripts/brass.gd")
const District = preload("res://scripts/district.gd")
var arsenal = preload("res://scripts/arsenal.gd").new()
const ACTIVE_ENEMIES := [0,6,12,3,10,1,7,13,11,4,2,8,14,16,5,9,15,17,18,19]
var repair_clock := 0.0
func group_has(types: Array) -> bool:
    return enemy_alive and not boss_active and enemy_type in types

func repair_group() -> void:
    if enemy_alive and not boss_active and enemy_hp > 0 and enemy_hp < enemy_max_health():
        enemy_hp = mini(enemy_max_health(),enemy_hp+6)
        damage_numbers.append({"x":enemy_x,"y":FLOOR-95,"t":.7,"text":"+6"})

# Preserve the legacy projectile-speed seed for bosses; never spawn these as ordinary enemies.
const LEGACY_BOSS_PROJECTILE_TYPES := [0, 1, 2, 3, 4, 7, 8, 9, 10, 13, 15, 16, 17]
var factory_specials = preload("res://scripts/factory_specials.gd").new()
var primary_special: Dictionary = {}
var enemy_combat_atlas: Texture2D = preload("res://scripts/sprite_bank.gd").sprite(preload("res://art/factory_enemies_73.png"), false)
var boss_combat_atlas: Texture2D = preload("res://scripts/sprite_bank.gd").sprite(preload("res://art/factory_bosses_73.png"), false)
var turret_art: Texture2D = preload("res://art/sentry16.png")
var mine_art: Texture2D = preload("res://art/pixel_mine.png")
var orb_art: Texture2D = preload("res://art/pixel_electric_orb.png")
var wrench_sprite: Texture2D = preload("res://art/pixel_wrench_clean.png")
var survivor_block: Texture2D = preload("res://scripts/sprite_bank.gd").sprite(preload("res://art/survivor_block.png"), true)
var experimental_chair: Texture2D = preload("res://art/experimental_chair.png")
var survivor_poses: Texture2D = preload("res://scripts/sprite_bank.gd").sprite(preload("res://art/hero_style_53.png"), true)
var injured_poses: Texture2D = preload("res://scripts/sprite_bank.gd").sprite(preload("res://art/hero_injured_86.png"), true)
const INJURED_RECTS := [
    [[128,18,135,372],[437,31,179,360],[772,55,223,335],[1167,102,196,291]],
    [[97,418,162,355],[403,436,240,337],[749,468,280,305],[1131,497,259,274]],
    [[54,827,245,217],[362,844,325,200],[724,863,301,182],[1086,885,338,161]]]
var unarmed_poses: Texture2D = preload("res://scripts/sprite_bank.gd").sprite(preload("res://art/hero_unarmed_55.png"), true)
var blade_implant_poses: Texture2D = preload("res://scripts/sprite_bank.gd").sprite(preload("res://art/hero_katana_60.png"), true)
var hammer_poses: Texture2D = preload("res://scripts/sprite_bank.gd").sprite(preload("res://art/hero_hammer_60.png"), true)
var fists_implant_poses: Texture2D = preload("res://scripts/sprite_bank.gd").sprite(preload("res://art/hero_fists_implant_58.png"), true)
var fist_combo_poses: Texture2D = preload("res://scripts/sprite_bank.gd").sprite(preload("res://art/hero_fist_combo_60.png"), true)
var fist_combo_100: Texture2D = preload("res://scripts/sprite_bank.gd").sprite(preload("res://art/fist_combo_100.png"), true)
var fist_mobility_101: Texture2D = preload("res://scripts/sprite_bank.gd").sprite(preload("res://art/fist_mobility_101.png"), true)
var fist_arcs_101: Texture2D = preload("res://scripts/sprite_bank.gd").sprite(preload("res://art/fist_arcs_101.png"), true)
var fist_arc_time := 0.0
var fist_arc_step := 0
var fist_arc_facing := 1
var disc_launcher_poses: Texture2D = preload("res://scripts/sprite_bank.gd").sprite(preload("res://art/hero_disc_72.png"), true)
var survivor_portraits: Texture2D = preload("res://scripts/sprite_bank.gd").sprite(preload("res://art/survivor_portraits_pixel.png"), true)
var cutscene_boss := -1
var cutscene_step := 0
var cutscene_elapsed := 0.0
var cutscene_finished := false
const CUTSCENE_STEP_TIME := 5.5
const MODULE_NAMES := ["КИБЕР-РУКИ", "КИБЕР-СПИНА", "КИБЕР-НОГИ", "КИБЕР-ГЛАЗА", "КИБЕР-ШЕЯ"]
const STORY_KEYS := ["arm", "back", "legs", "eyes", "neck"]
const STATION_X := 290.0
const STORY_BUTTON := Rect2(340, 115, 280, 38)
var story_order_version := 3
var pending_boss := -1
var recovery_stage := 0 # 1: search, 2: install, 0: complete
var recovery_x := 700.0
const NEW_ROBOT_NAMES := ["Паук", "Жук", "Дрон", "Гуманоид", "Змея", "Скат", "Робот-собака", "Штормовой дрон", "Осадный жук", "Богомол"]
const BOSS_MODEL_IDS := [0, 6, 7, 8, 9]
var menu_art: Texture2D = preload("res://art/menu_factory_48.png")
# Alpha 2.1: separated 2021 industrial sci-fi UI artwork, wired to game controls.
var ui_sprites := {
    "joystick": preload("res://art/ui2021/joystick.png"),
    "dash": preload("res://art/ui2021/dash.png"),
    "skill": preload("res://art/ui2021/skill.png"),
    "jump": preload("res://art/ui2021/jump.png"),
    "attack": preload("res://art/ui2021/attack.png"),
    "shield": preload("res://art/ui2021/shield.png"),
    "pulse": preload("res://art/ui2021/pulse.png"),
    "mine": preload("res://art/ui2021/mine.png"),
    "repair": preload("res://art/ui2021/repair.png"),
    "energy": preload("res://art/ui2021/energy.png"),
    "item": preload("res://art/ui2021/item.png"),
    "map": preload("res://art/ui2021/map.png"),
    "settings": preload("res://art/ui2021/settings.png"),
    "inventory": preload("res://art/ui2021/inventory.png"),
    "quest": preload("res://art/ui2021/quest.png")
}
var room_revision := 0
var mode := "menu"
var room := 0
var hero := Vector2(110, FLOOR)
var vel := Vector2.ZERO
var facing := 1
var left := false
var right := false
var jump := false
var attack := false
var attack_time := 0.0
var attack_duration := 0.32
var attack_facing := 1
var attack_hit_pending := false
var attack_burst_charged := false
var combat_hitstop := 0.0
var hero_hurt_time := 0.0
var hero_land_time := 0.0
var enemy_stagger := 0.0
var enemy_recovery := 0.0
var enemy_attack_duration := 0.62
var enemy_strike_fx := 0.0
var impact_time := 0.0
var impact_pos := Vector2.ZERO
var enemy_death_time := 0.0
var death_x := 0.0
var death_kind := 0
var death_direction := -1.0
var death_is_boss := false
var octagon_burst := 0.0
var octagon_burst_strength := 0.0
var invulnerable := 0.0
var health := 100
var upgrades := 0
var enemy_alive := true
var enemy_hp := 3
var enemy_flash := 0.0
var enemy_x := 670.0
var elapsed := 0.0
var touches := {}
var joystick_touch_index := -1
var joystick_axis := 0.0
var joystick_knob := Vector2.ZERO
var block_touch_index := -1
var block_held := false
var pulse_held := false
var pulse_touch_index := -1
const PULSE_RADIUS := 205.0
var rng := RandomNumberGenerator.new()
var boss_hp := 8
var ending_time := 0.0
var paused := false
var map_visible := false
var deaths := 0
var defeat_fx := 0.0
var defeat_x := 0.0
var enemy_patrol := 0.0
var enemy_state := "patrol"
var enemy_attack_timer := 0.0
var enemy_attack_cooldown := 1.4
var enemy_projectiles: Array[Vector2] = []
var shot_types: Array[int] = []
var projectile_directions: Array[float] = []
var weapon_index := -1 # -1 is the original wrench; 0..4 are new weapons.
var attack_weapon_index := -1
var weapon_special_cooldowns := [0.0, 0.0, 0.0, 0.0, 0.0]
var weapon_fx_timer := 0.0
var weapon_fx_radius := 0.0
var attack_queued := false
var combo_step := 0
var fist_combo_step := 0
var enemy_dodge_timer := 0.0
var enemy_dodge_cooldown := 0.0
var enemy_dodge_direction := 0.0
var combo_window := 0.0
var enemy_direction := -1.0
var enemy_anim := 0.0
var projectile_pending := false
var enemy_burst_left := 0
var enemy_burst_delay := 0.0
var enemy_burst_direction := -1.0
var hit_fx := 0.0
var final_stage := 0
var final_robot := false
var hero_step := 0.0
var hero_motion = HeroMotionState.new()
var visual_motion := 0.0
var visual_lean := 0.0
var model_names := ["Бронежук", "Механический паук", "Электродрон", "Робот-охранник", "Бронетаран", "Протокол защиты", "Дозорный", "Страж с электропосохом"]

var attack_cooldown := 0.0
var dash_time := 0.0
var dash_cooldown := 0.0
var jump_held := false
var coyote_time := 0.0
var jump_buffer := 0.0
var shield_time := 0.0
var shield_cooldown := 0.0
var pulse_cooldown := 0.0
var pulse_fx := 0.0
var turret_visual = preload("res://scripts/turret_visual.gd").new()
var boss_arena = preload("res://scripts/boss_arenas.gd").new()
var final_phase_started := false
var boss_phase := 0
var boss_action := "idle"
var boss_telegraph := 0.0
var boss_cooldown := 1.4
var boss_shockwaves: Array[Vector2] = []
var boss_stun := 0.0
var boss_flash := 0.0
# Alpha 1.4: exploration, loot, platforming, new abilities and fairer telegraphs.
const MAX_HEALTH := 100
const CHARGE_SECONDS := 0.55
var attack_held := false
var attack_touch_index := -1
var attack_charge := 0.0
var charged_next := false
var current_charged := false
var current_critical := false
var dash_hit_ids: Dictionary = {}
var player_discs: Array[Dictionary] = []
var vision_time := 0.0
var vision_cooldown := 0.0

func max_health() -> int:
    return (62 if has_implant("back", 1) else 50) + 25 * implant_level("eyes")

func has_cyber_arm() -> bool:
    return has_implant("arm", 4) or legacy_arm

const MAX_ENERGY := 100.0
var energy := 100.0
var energy_recovery_delay := 0.0
const COST_DASH := 18.0
const COST_SHIELD := 28.0
const COST_PULSE := 34.0
const COST_MINE := 24.0
var scrap := 0
var repair_kits := 2
var looted_ids: Array[String] = []
var loot_items: Array[Dictionary] = []
var turrets: Array[Dictionary] = []
var hazards: Array[Dictionary] = []
var platforms: Array[Rect2] = []
var mine_cooldown := 0.0
var player_mines: Array[Dictionary] = []
var enemy_strike_pending := false
var air_jumps := 0
var boss_charge_time := 0.0
var boss_charge_dir := -1.0
var boss_mines: Array[Vector2] = []
var boss_move_count := 0
var boss_attack_fx := 0.0
var boss_attack_kind := ""
var boss_target_x := 0.0
var boss_traps: Array[Vector2] = []
var room_intro_time := 0.0
var notice_time := 0.0
var notice_text := ""
var screen_shake := 0.0
var mine_fx: Array[Vector2] = []
var sound_pool: Array[AudioStreamPlayer] = []
var sfx_weapon_wrench: AudioStream = preload("res://audio/weapon_wrench.wav")
var sfx_weapon_blade: AudioStream = preload("res://audio/weapon_blade.wav")
var sfx_weapon_hammer: AudioStream = preload("res://audio/weapon_hammer.wav")
var sfx_weapon_fists: AudioStream = preload("res://audio/weapon_fists.wav")
var sfx_weapon_disc: AudioStream = preload("res://audio/weapon_disc.wav")
var sfx_robot_impact: AudioStream = preload("res://audio/robot_impact.wav")
var sfx_swing: AudioStream = preload("res://audio/swing.wav")
var sfx_octagon: AudioStream = preload("res://audio/octagon_hit.wav")
var sfx_hit: AudioStream = preload("res://audio/metal_hit.wav")
var sfx_pickup: AudioStream = preload("res://audio/pickup.wav")
var sfx_zap: AudioStream = preload("res://audio/zap.wav")
var sfx_hurt: AudioStream = preload("res://audio/hurt.wav")
var sfx_warning: AudioStream = preload("res://audio/warning.wav")
var sfx_repair: AudioStream = preload("res://audio/repair.wav")
var sfx_shield: AudioStream = preload("res://audio/shield.wav")
# Alpha 1.6: exploration, combat readability, and accessibility.
var difficulty := 1
var camera_shake_enabled := true
var ui_opacity := 0.84
var damage_numbers: Array[Dictionary] = []
var debris_particles: Array[Dictionary] = []
var footstep_fx: Array[Dictionary] = []
var parry_window := 0.0
var parry_cooldown := 0.0
var perfect_parries := 0
var kills := 0
var explored_sectors: Array[int] = []
var room_time := 0.0
var best_room_times: Array[float] = []
var checkpoint_x := 95.0
var checkpoint_active := false
var hint_index := 0
var tutorial_enabled := true
var slow_motion := 0.0
var enemy_enraged := false
var enemy_shot_spread := 0.0
var hero_trail: Array[Vector2] = []
var pickup_streak := 0
var pickup_streak_timer := 0.0
var boss_intro_shown := false
var enemy_last_hit := 0.0
var menu_selection := 0
var menu_flash := 0.0
var menu_pending := -1
var campaign_started := false
var opening_seen := false
var opening_replay := false
var cinematics: Node2D
var story_selection := 0
var story_buttons := [Rect2(300, 200, 360, 50), Rect2(300, 257, 360, 50), Rect2(300, 314, 360, 50), Rect2(300, 371, 360, 49)]
var loading_time := 0.0
var loading_new_game := false
var menu_buttons := [Rect2(68, 194, 278, 51), Rect2(68, 252, 278, 51), Rect2(68, 310, 278, 51), Rect2(68, 368, 278, 51), Rect2(68, 426, 278, 51)]


# WORLD50: 50 playable rooms arranged on a real 10x5 grid; five bosses.
const WORLD_ROOMS := 100
const MAIN_ROOMS := 50
const BRANCH_LENGTH := 5
const BRANCH_EXT_START := 75
const WORLD_COLUMNS := 10
const WORLD_ROWS := 10
const BOSS_ROOMS := [9, 19, 29, 39, 49]
const BOSS_REWARDS := MODULE_NAMES
const ENEMY_NAMES := ["Бронежук", "Паук-резак", "Электродрон", "Патрульный", "Бронетаран", "Огнемётчик", "Лазерный дозор", "Магнитный клещ", "Снайпер", "Механическая оса", "Кислотник", "Сапёр", "Тесла-шар", "Бурильщик", "Плазменный жук", "Стальной волк", "Крио-дрон", "Ракетчик", "Щитоносец", "Теневой робот"]
var med_potions := 3
var defeated_rooms: Array[int] = []
var earned_boss_rewards: Array[int] = []
var legacy_arm := false
var inventory_visible := false
var map_marks: Array[int] = []
var enemy_type := 0
var dog_lunge_time := 0.0
var dog_lunge_direction := 1.0
var dog_lunge_hit := false
var boss_active := false
var room_backdrop: Array[Texture2D] = []
func is_endless_mode() -> bool:
    return false
func room_display_number() -> int:
    return room + 1
func enemy_max_health() -> int:
    var base := 500 if boss_active else 150 if enemy_type in FactoryEnemies.TANK else 100
    return ceili(float(base) * [1.0, 1.5, 2.0][difficulty])
func room_intro_text() -> String:
    return "КОМНАТА %d / 100 — %s" % [room_display_number(), NAMES[sector_index()]]

func sector_index() -> int:
    return room_sector(room)
func boss_room() -> bool:
    return BOSS_ROOMS.has(room)
func room_sector(index: int) -> int:
    if index < MAIN_ROOMS: return clampi(int(index / 10), 0, 4)
    if index < BRANCH_EXT_START: return clampi(int((index - MAIN_ROOMS) / BRANCH_LENGTH), 0, 4)
    return clampi(int((index - BRANCH_EXT_START) / BRANCH_LENGTH), 0, 4)
func branch_anchor(sector: int) -> int:
    return sector * 10 + 4
func branch_first(sector: int) -> int:
    return MAIN_ROOMS + sector * BRANCH_LENGTH
func room_map_cell(index: int) -> Vector2i:
    var sector := room_sector(index)
    if index < MAIN_ROOMS:
        var col := index % 10
        if sector % 2 == 1: col = 9 - col
        return Vector2i(col, sector * 2)
    var offset := (index - MAIN_ROOMS) % BRANCH_LENGTH if index < BRANCH_EXT_START else BRANCH_LENGTH + (index - BRANCH_EXT_START) % BRANCH_LENGTH
    return Vector2i(offset if sector % 2 == 0 else 9 - offset, sector * 2 + 1)
func branch_destination(index: int) -> int:
    var sector := room_sector(index)
    if index == branch_anchor(sector) and sector in [1, 3] and not has_implant("eyes", 2): return -1
    if index == branch_anchor(sector) and sector == 4 and not has_cyber_arm(): return -1
    if index == branch_anchor(sector): return branch_first(sector)
    if index == branch_first(sector): return branch_anchor(sector)
    return -1
func travel_branch() -> bool:
    var destination := branch_destination(room)
    if destination < 0 or enemy_alive or not turrets.is_empty() or mode != "play" or paused or map_visible or inventory_visible:
        return false
    room = destination
    enter_room()
    notice_text = "БОКОВОЙ ПРОХОД: ИССЛЕДУЙТЕ КОМПЛЕКС"
    notice_time = 2.5
    return true
# Adjacent chunks share one continuous local coordinate plane at the seam.
func previous_corridor_room(index: int) -> int:
    if index < MAIN_ROOMS: return index - 1 if index > 0 else -1
    if index < BRANCH_EXT_START:
        return index - 1 if (index - MAIN_ROOMS) % BRANCH_LENGTH > 0 else -1
    if (index - BRANCH_EXT_START) % BRANCH_LENGTH == 0:
        return branch_first(room_sector(index)) + BRANCH_LENGTH - 1
    return index - 1
func previous_visual_room(index: int) -> int:
    return previous_corridor_room(index)
func next_corridor_room(index: int) -> int:
    if index < MAIN_ROOMS: return index + 1 if index < MAIN_ROOMS - 1 else -1
    if index < BRANCH_EXT_START:
        if (index - MAIN_ROOMS) % BRANCH_LENGTH == BRANCH_LENGTH - 1:
            return BRANCH_EXT_START + room_sector(index) * BRANCH_LENGTH
        return index + 1
    return index + 1 if (index - BRANCH_EXT_START) % BRANCH_LENGTH < BRANCH_LENGTH - 1 else -1
func move_corridor(direction: int) -> bool:
    if direction not in [-1, 1] or enemy_alive or not turrets.is_empty() or recovery_stage > 0: return false
    var destination := next_corridor_room(room) if direction > 0 else previous_corridor_room(room)
    if destination < 0: return false
    var old_pos := hero
    var old_velocity := vel
    var old_camera := camera_x
    room = destination
    enter_room()
    hero = Vector2(old_pos.x - W * direction, old_pos.y)
    vel = old_velocity
    camera_x = old_camera - W * direction
    upgrades = mini(earned_boss_rewards.size(), 5)
    return true
func travel_back() -> bool:
    if enemy_alive or not turrets.is_empty() or recovery_stage > 0: return false
    var previous := previous_corridor_room(room)
    if previous < 0: return false
    room = previous
    enter_room()
    hero.x = 855.0
    camera_x = clampf(hero.x, W / (2.0 * CAMERA_ZOOM), W - W / (2.0 * CAMERA_ZOOM))
    return true
func use_med_potion() -> void:
    if med_potions <= 0 or health >= max_health(): return
    med_potions -= 1
    health = mini(max_health(), health + 60)
    play_sfx(sfx_repair)
    notice_text = "ЗЕЛЬЕ: +60 HP"
    notice_time = 1.5
    save_game()
func handle_map_tap(point: Vector2) -> bool:
    var origin := Vector2(175, 126)
    var step := Vector2(62, 30)
    var size := Vector2(48, 22)
    for i in range(WORLD_ROOMS):
        if explored_sectors.has(i) and Rect2(origin + Vector2(room_map_cell(i)) * step, size).has_point(point):
            if map_marks.has(i): map_marks.erase(i)
            else: map_marks.append(i)
            save_game()
            return true
    return false

func draw_world_map() -> void:
    draw_rect(Rect2(58, 45, 844, 450), Color("101b29", 0.98))
    draw_rect(Rect2(58, 45, 844, 450), Color("7299aa"), false, 2.0)
    txt("КАРТА КОМПЛЕКСА", Vector2(90, 85), 24, Color("eac496"))
    txt("КОМНАТА %d / %d   •   ОТКРЫТО %d" % [room + 1, WORLD_ROOMS, explored_sectors.size()], Vector2(90, 112), 15, Color("a6c4d0"))
    var origin := Vector2(175, 126)
    var step := Vector2(62, 30)
    var size := Vector2(48, 22)
    for i in range(WORLD_ROOMS):
        if not explored_sectors.has(i): continue
        var prev := previous_corridor_room(i)
        if i >= MAIN_ROOMS and i < BRANCH_EXT_START and (i - MAIN_ROOMS) % BRANCH_LENGTH == 0:
            prev = branch_anchor(room_sector(i))
        if prev >= 0 and explored_sectors.has(prev):
            var a := origin + Vector2(room_map_cell(i)) * step + size / 2
            var b := origin + Vector2(room_map_cell(prev)) * step + size / 2
            draw_line(a, b, Color("789cab"), 3)
    for i in range(WORLD_ROOMS):
        if not explored_sectors.has(i) and i != room: continue
        var xy := origin + Vector2(room_map_cell(i)) * step
        var fill := Color("304b5d") if i < MAIN_ROOMS else Color("544b59")
        if defeated_rooms.has(i): fill = Color("466f67")
        if BOSS_ROOMS.has(i): fill = Color("805155")
        draw_rect(Rect2(xy, size), fill)
        var ink := Color("d9c09b") if i == room else Color("8caaac")
        draw_rect(Rect2(xy, size), ink, false, 2)
        if BOSS_ROOMS.has(i): draw_circle(xy + size / 2, 4, Color("ffb777"))
        if map_marks.has(i): draw_circle(xy + Vector2(size.x - 7, 6), 3, Color("ffe26c"))
        if i == room and (enemy_alive or not turrets.is_empty()): draw_rect(Rect2(xy + Vector2(2, 7), Vector2(4, 8)), Color("f08370"))
        if i == room: draw_circle(xy + size / 2, 5, Color("6bdcf1"))
    txt("● ВЫ ЗДЕСЬ     ЗЕЛЁНЫЙ — ЗАЧИЩЕНО     ОРАНЖЕВЫЙ — БОСС", Vector2(91, 449), 15, Color("c9dedc"))
    txt("КОСНИСЬ КОМНАТЫ — МЕТКА  •  TAB — ЗАКРЫТЬ", Vector2(470, 480), 13, Color("9eb4c2"))
func weapon_pose_atlas(index: int) -> Texture2D:
    match index:
        0: return blade_implant_poses
        1: return hammer_poses
        2: return fists_implant_poses
        3: return survivor_poses
        4: return disc_launcher_poses
        _: return survivor_poses

func weapon_name() -> String:
    var names := ["КЛИНОК", "МОЛОТ", "КИБЕР-КУЛАКИ", "", "МАГНИТНЫЙ ДИСК"]
    return "ГАЕЧНЫЙ КЛЮЧ" if weapon_index < 0 else names[weapon_index]

var campaign_shop_profile: Dictionary = {}

func implant_level(key: String) -> int:
    return int(campaign_shop_profile.get("implant_" + key, 0))

func has_implant(key: String, story_threshold: int) -> bool:
    if story_order_version >= 3 and not is_endless_mode():
        return earned_boss_rewards.has(STORY_KEYS.find(key)) or implant_level(key) > 0
    return upgrades >= story_threshold or implant_level(key) > 0

func implant_part_enabled(part: int) -> bool:
    var keys := ["back", "eyes", "legs", "arm", "neck"]
    if part < 0 or part >= keys.size(): return false
    if story_order_version >= 3 and not is_endless_mode(): return has_implant(keys[part], part + 1)
    return upgrades > part or implant_level(keys[part]) > 0

func max_energy() -> float:
    return MAX_ENERGY + 50.0 * implant_level("eyes")

func attack_multiplier() -> float:
    var arm_factor := 1.0 + 0.25 * implant_level("arm")
    var crit_factor := 2.0 + 0.20 * implant_level("neck") if current_critical else 1.0
    return arm_factor * crit_factor

func attack_damage(base: int) -> int:
    return roundi(float(base) * attack_multiplier())

func pulse_radius() -> float:
    return PULSE_RADIUS * (1.0 + 0.10 * implant_level("back"))

func pulse_damage() -> int:
    return roundi(2.0 * (1.0 + 0.25 * implant_level("back")))

func cycle_weapon() -> void:
    if mode != "play" or paused or attack_time > 0.0 or attack_held: return
    var shop_profile := preload("res://scripts/endless_profile.gd").load_profile()
    for attempt in range(5):
        weapon_index += 1
        if weapon_index == 3: weapon_index = 4
        if weapon_index > 4: weapon_index = -1
        if preload("res://scripts/endless_profile.gd").owns_weapon(shop_profile, weapon_index): break
    notice_text = "ОРУЖИЕ: " + weapon_name()
    notice_time = 1.6
    save_game()

func can_charge_attack() -> bool:
    return weapon_index >= 0 or has_cyber_arm()

func draw_inventory() -> void:
    draw_rect(Rect2(170, 110, 620, 325), Color(0.018, 0.035, 0.052, 0.97))
    draw_rect(Rect2(170, 110, 620, 325), Color("a5bac4"), false, 2.0)
    txt("ИНВЕНТАРЬ", Vector2(205, 151), 28, Color("ffc58d"))
    txt("ЗЕЛЬЯ: %d    РЕМКОМПЛЕКТЫ: %d" % [med_potions, repair_kits], Vector2(210, 205), 19)
    txt("ДЕТАЛИ: %d    МОДУЛИ: %d/5" % [scrap, earned_boss_rewards.size()], Vector2(210, 250), 19)
    txt("ОРУЖИЕ: " + weapon_name(), Vector2(210, 292), 19, Color("e7c8a4"))
    if weapon_index >= 0:
        var data := WeaponCatalog.get_weapon(weapon_index)
        var energy_info := {0:"4 / 10", 1:"10 / 25", 2:"5 / 5", 4:"30 / 30"}
        txt("УРОН: %d   ЭНЕРГИЯ: %s" % [int(data["damage"]), energy_info.get(weapon_index, "0")], Vector2(210, 320), 14, Color("a7cecd"))
        var hint := "УДЕРЖИВАЙ УДАР 0,55 С, ЗАТЕМ ОТПУСТИ"
        txt(hint, Vector2(210, 341), 12, Color("a7cecd"))
    else:
        txt("КЛАВИША X ИЛИ КНОПКА НИЖЕ МЕНЯЕТ ОРУЖИЕ", Vector2(210, 325), 13, Color("a7cecd"))
    draw_rect(Rect2(205, 350, 550, 51), Color("294850"))
    draw_rect(Rect2(205, 350, 550, 51), Color("91b7b5"), false, 1.5)
    txt("СМЕНИТЬ ОРУЖИЕ  •  X", Vector2(224, 382), 19)
    txt("КОСНИСЬ ВНЕ КНОПКИ, ЧТОБЫ ЗАКРЫТЬ", Vector2(210, 424), 13)

func _ready() -> void:
    texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    options.load_options()
    options.apply_audio()
    options.apply_window()
    for i in range(8):
        var player := AudioStreamPlayer.new()
        player.volume_db = -12.0
        player.bus = "Effects"
        add_child(player)
        sound_pool.append(player)
    cinematics = OpeningPlayer.new()
    add_child(cinematics)
    cinematics.completed.connect(_on_opening_completed)
    rng.randomize()
    load_controls()
    campaign_shop_profile = preload("res://scripts/endless_profile.gd").load_profile()
    load_game()
    if options.difficulty >= 0: difficulty = options.difficulty
    if options.tutorials >= 0: tutorial_enabled = bool(options.tutorials)
    queue_redraw()

func play_sfx(stream: AudioStream) -> void:
    for player in sound_pool:
        if not player.playing:
            player.stream = stream
            player.play()
            return

func set_game_paused(value: bool) -> void:
    paused = value
    for player in sound_pool: player.stream_paused = value
    if value:
        pause_selection = 0
        touches.clear()
        joystick_touch_index = -1; joystick_axis = 0.0; joystick_knob = Vector2.ZERO
        block_touch_index = -1; block_held = false
        attack_touch_index = -1; attack_held = false; attack_charge = 0.0
        pulse_touch_index = -1; pulse_held = false; jump_held = false; jump = false

func pause_action(index: int) -> void:
    match index:
        0: set_game_paused(false)
        1:
            settings_from_pause = true
            settings_selection = 0
            mode = "settings"
        2:
            save_game()
            set_game_paused(false)
            mode = "menu"
        3: get_tree().quit()

func settings_rect(index: int) -> Rect2:
    var col := int(index / 6)
    var row := index % 6
    return Rect2(91 + col * 398, 114 + row * 50, 380, 42)

func settings_back() -> void:
    mode = "play" if settings_from_pause else "menu"
    settings_from_pause = false

func settings_action(index: int, direction: int = 1) -> void:
    match index:
        0: options.quality = posmod(options.quality + direction, 3)
        1: options.intensity = posmod(options.intensity + direction * 25, 125)
        2: options.master = posmod(options.master + direction * 20, 120)
        3: options.music = posmod(options.music + direction * 20, 120)
        4: options.effects = posmod(options.effects + direction * 20, 120)
        5:
            if OS.has_feature("mobile"): return
            options.fullscreen = not options.fullscreen
        6:
            if OS.has_feature("mobile"): return
            options.resolution = posmod(options.resolution + direction, GameOptions.RESOLUTIONS.size())
        7:
            difficulty = posmod(difficulty + direction, 3)
            options.difficulty = difficulty
        8:
            tutorial_enabled = not tutorial_enabled
            options.tutorials = int(tutorial_enabled)
        9: mode = "controls"; return
        10: Localizer.open_picker(); return
        11: settings_back(); return
    options.apply_audio()
    if index in [5, 6]: options.apply_window()
    if options.save_options() != OK: push_warning("Could not save game settings")

func settings_label(index: int) -> String:
    match index:
        0: return "ЭФФЕКТЫ: %s" % ["НИЗКО", "СРЕДНЕ", "ВЫСОКО"][options.quality]
        1: return "АТМОСФЕРА: %d%%" % options.intensity
        2: return "ОБЩАЯ ГРОМКОСТЬ: %d%%" % options.master
        3: return "МУЗЫКА: %d%%" % options.music
        4: return "ЗВУКИ: %d%%" % options.effects
        5: return "ЭКРАН: АВТО" if OS.has_feature("mobile") else "ЭКРАН: %s" % ("ПОЛНЫЙ" if options.fullscreen else "ОКНО")
        6: return "РАЗРЕШЕНИЕ: АВТО" if OS.has_feature("mobile") else "РАЗРЕШЕНИЕ: %d × %d" % [GameOptions.RESOLUTIONS[options.resolution].x, GameOptions.RESOLUTIONS[options.resolution].y]
        7: return "СЛОЖНОСТЬ: %s" % ["ЛЕГКО", "НОРМА", "СЛОЖНО"][difficulty]
        8: return "ПОДСКАЗКИ: %s" % ["ВЫКЛ", "ВКЛ"][int(tutorial_enabled)]
        9: return "НАСТРОИТЬ УПРАВЛЕНИЕ"
        10: return "ЯЗЫК / LANGUAGE"
        _: return "НАЗАД"

# A swing is heard even on a miss; impacts are played separately on contact.
func weapon_attack_sound(index: int) -> AudioStream:
    match index:
        0: return sfx_weapon_blade
        1: return sfx_weapon_hammer
        2: return sfx_weapon_fists
        4: return sfx_weapon_disc
        _: return sfx_weapon_wrench

func save_game() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("progress", "campaign_started", campaign_started)
    cfg.set_value("progress", "opening_seen", opening_seen)
    cfg.set_value("progress", "room", room)
    cfg.set_value("progress", "med_potions", med_potions)
    cfg.set_value("progress", "defeated_rooms", defeated_rooms)
    cfg.set_value("progress", "earned_boss_rewards", earned_boss_rewards)
    cfg.set_value("progress", "story_order_version", story_order_version)
    cfg.set_value("progress", "pending_boss", pending_boss)
    cfg.set_value("progress", "recovery_stage", recovery_stage)
    cfg.set_value("progress", "recovery_x", recovery_x)
    cfg.set_value("progress", "upgrades", upgrades)
    cfg.set_value("progress", "weapon_index", weapon_index)
    cfg.set_value("progress", "energy", energy)
    cfg.set_value("progress", "module_order_version", 2)
    cfg.set_value("progress", "legacy_arm", legacy_arm)
    cfg.set_value("progress", "health", health)
    cfg.set_value("progress", "applied_eye_level", implant_level("eyes"))
    cfg.set_value("progress", "health_scale", 100)
    cfg.set_value("progress", "final_phase_started", final_phase_started)
    cfg.set_value("progress", "deaths", deaths)
    cfg.set_value("progress", "scrap", scrap)
    cfg.set_value("progress", "repair_kits", repair_kits)
    cfg.set_value("progress", "looted_ids", looted_ids)
    cfg.set_value("progress", "difficulty", difficulty)
    cfg.set_value("progress", "kills", kills)
    cfg.set_value("progress", "perfect_parries", perfect_parries)
    cfg.set_value("progress", "explored_sectors", explored_sectors)
    cfg.set_value("progress", "map_marks", map_marks)
    cfg.set_value("progress", "best_room_times", best_room_times)
    cfg.set_value("progress", "tutorial_enabled", tutorial_enabled)
    cfg.set_value("progress", "camera_shake_enabled", camera_shake_enabled)
    cfg.save("user://deadworkshop_alpha_2_6_50_rooms.cfg")

func load_game() -> void:
    var cfg := ConfigFile.new()
    if cfg.load("user://deadworkshop_alpha_2_6_50_rooms.cfg") == OK:
        campaign_started = bool(cfg.get_value("progress", "campaign_started", true))
        opening_seen = bool(cfg.get_value("progress", "opening_seen", false))
        room = clampi(int(cfg.get_value("progress", "room", 0)), 0, WORLD_ROOMS - 1)
        med_potions = maxi(0, int(cfg.get_value("progress", "med_potions", 3)))
        defeated_rooms.clear()
        for v in cfg.get_value("progress", "defeated_rooms", []): defeated_rooms.append(int(v))
        earned_boss_rewards.clear()
        for v in cfg.get_value("progress", "earned_boss_rewards", []): earned_boss_rewards.append(int(v))
        story_order_version = int(cfg.get_value("progress", "story_order_version", 2))
        pending_boss = clampi(int(cfg.get_value("progress", "pending_boss", -1)), -1, 4)
        recovery_stage = clampi(int(cfg.get_value("progress", "recovery_stage", 0)), 0, 2)
        recovery_x = clampf(float(cfg.get_value("progress", "recovery_x", 700.0)), 90.0, W - 90.0)
        if pending_boss < 0 or room != BOSS_ROOMS[pending_boss]:
            pending_boss = -1; recovery_stage = 0
        upgrades = maxi(clampi(int(cfg.get_value("progress", "upgrades", 0)), 0, 5), mini(earned_boss_rewards.size(), 5))
        weapon_index = clampi(int(cfg.get_value("progress", "weapon_index", -1)), -1, 4)
        if not preload("res://scripts/endless_profile.gd").owns_weapon(preload("res://scripts/endless_profile.gd").load_profile(), weapon_index): weapon_index = -1
        var previous_eyes := clampi(int(cfg.get_value("progress", "applied_eye_level", 0)), 0, 3)
        var new_eye_levels := maxi(0, implant_level("eyes") - previous_eyes)
        energy = clampf(float(cfg.get_value("progress", "energy", 100.0)) + new_eye_levels * 50.0, 0.0, max_energy())
        legacy_arm = bool(cfg.get_value("progress", "legacy_arm", false))
        if int(cfg.get_value("progress", "module_order_version", 1)) < 2 and upgrades >= 1:
            legacy_arm = true
        var saved_health := int(cfg.get_value("progress", "health", 5))
        if int(cfg.get_value("progress", "health_scale", 5)) == 5:
            saved_health *= 20
        health = clampi(saved_health + new_eye_levels * 25, 1, max_health())
        final_phase_started = bool(cfg.get_value("progress", "final_phase_started", false))
        deaths = maxi(0, int(cfg.get_value("progress", "deaths", 0)))
        scrap = maxi(0, int(cfg.get_value("progress", "scrap", 0)))
        repair_kits = clampi(int(cfg.get_value("progress", "repair_kits", 2)), 0, 5)
        difficulty = clampi(int(cfg.get_value("progress", "difficulty", 1)), 0, 2)
        kills = maxi(0, int(cfg.get_value("progress", "kills", 0)))
        perfect_parries = maxi(0, int(cfg.get_value("progress", "perfect_parries", 0)))
        explored_sectors.clear()
        for v in cfg.get_value("progress", "explored_sectors", []): explored_sectors.append(int(v))
        map_marks.clear()
        for v in cfg.get_value("progress", "map_marks", []):
            if int(v) >= 0 and int(v) < WORLD_ROOMS: map_marks.append(int(v))
        best_room_times.clear()
        for v in cfg.get_value("progress", "best_room_times", []): best_room_times.append(float(v))
        tutorial_enabled = bool(cfg.get_value("progress", "tutorial_enabled", true))
        camera_shake_enabled = bool(cfg.get_value("progress", "camera_shake_enabled", true))
        looted_ids.clear()
        for entry in cfg.get_value("progress", "looted_ids", []):
            looted_ids.append(str(entry))
    if options.difficulty >= 0: difficulty = options.difficulty
    if options.tutorials >= 0: tutorial_enabled = bool(options.tutorials)

func begin_boss_cutscene(index: int) -> void:
    cutscene_boss = clampi(index, 0, 4)
    cutscene_step = 0
    cutscene_elapsed = 0.0
    cutscene_finished = false
    mode = "cutscene"
    touches.clear()
    left = false
    right = false
    jump_held = false
    paused = false
    save_game()

func advance_boss_cutscene() -> void:
    if mode != "cutscene": return
    cutscene_step += 1
    cutscene_elapsed = 0.0
    if cutscene_step >= 4:
        # Installing a module persists and affects the animated cyborg sprite.
        if not earned_boss_rewards.has(cutscene_boss): earned_boss_rewards.append(cutscene_boss)
        pending_boss = -1
        recovery_stage = 0
        upgrades = maxi(upgrades, mini(earned_boss_rewards.size(), 5))
        health = mini(max_health(), health + 40)
        save_game()
        if cutscene_boss == 4:
            mode = "play"
            notice_text = "ПУТЬ НАРУЖУ ОТКРЫТ"
            notice_time = 3.0
        else:
            mode = "play"
            notice_text = "УСТАНОВЛЕНО: %s" % MODULE_NAMES[cutscene_boss]
            notice_time = 3.0
        cutscene_boss = -1

func skip_boss_cutscene() -> void:
    # Complete through the same path as normal playback so rewards and saves
    # are committed exactly once, including when the final boss is skipped.
    if mode != "cutscene": return
    cutscene_step = 3
    advance_boss_cutscene()

func request_story_advance() -> void:
    # The first tap reveals the rest of the text, the next advances the shot.
    if cutscene_elapsed < 3.0:
        cutscene_elapsed = 3.0
    elif mode == "cutscene":
        advance_boss_cutscene()
    elif mode == "prologue":
        advance_prologue()

func draw_story_scene() -> void:
    if mode == "prologue":
        SurvivorStory.draw_prologue(self, cutscene_step, cutscene_elapsed)
    elif mode == "cutscene":
        SurvivorStory.draw(self, survivor_portraits, cutscene_boss, cutscene_step, cutscene_elapsed, false, upgrades)
        draw_rect(Rect2(800, 0, 160, 39), Color(0.07, 0.09, 0.11, 0.95))
        txt("ПРОПУСТИТЬ", Vector2(808, 26), 14, Color("c4b1a2"))
    elif mode == "ending":
        var ending_step := mini(3, int(ending_time / 4.0))
        SurvivorStory.draw(self, survivor_portraits, 4, ending_step, fmod(ending_time, 4.0), true, upgrades)

func start_game(new_game: bool) -> void:
    if not new_game: load_game()
    campaign_started = true
    if new_game:
        story_order_version = 3
        pending_boss = -1
        recovery_stage = 0
        room = 0
        med_potions = 3
        defeated_rooms.clear()
        earned_boss_rewards.clear()
        upgrades = 0
        weapon_index = -1
        energy = max_energy()
        energy_recovery_delay = 0.0
        weapon_special_cooldowns = [0.0, 0.0, 0.0, 0.0, 0.0]
        legacy_arm = false
        health = max_health()
        boss_hp = 24
        deaths = 0
        scrap = 0
        repair_kits = 2
        kills = 0
        perfect_parries = 0
        explored_sectors.clear()
        map_marks.clear()
        best_room_times.clear()
        looted_ids.clear()
        boss_move_count = 0
        final_phase_started = false
    mode = "play"
    joystick_touch_index = -1
    joystick_axis = 0.0
    joystick_knob = Vector2.ZERO
    block_touch_index = -1
    block_held = false
    pulse_held = false
    pulse_touch_index = -1
    attack_held = false
    attack_charge = 0.0
    vision_time = 0.0
    vision_cooldown = 0.0
    touches.clear()
    left = false
    right = false
    jump_held = false
    paused = false
    enter_room()
    if new_game and not is_endless_mode():
        start_opening(false)

func start_opening(replay: bool) -> void:
    opening_replay = replay
    mode = "opening_demo"
    touches.clear()
    cinematics.begin()

func _on_opening_completed(_skipped: bool) -> void:
    if opening_replay:
        mode = "story_menu"
    else:
        opening_seen = true
        mode = "play"
        save_game()

func story_interaction_available() -> bool:
    if is_endless_mode() or recovery_stage <= 0 or mode != "play" or paused or map_visible or inventory_visible: return false
    var x := recovery_x if recovery_stage == 1 else STATION_X
    return absf(hero.x - x) <= 110.0 and hero.y > FLOOR - 140.0

func interact_story() -> bool:
    if not story_interaction_available(): return false
    if recovery_stage == 1:
        recovery_stage = 2
        notice_text = "ДЕТАЛИ НАЙДЕНЫ. ПОДОЙДИ К СТАНКУ"
        notice_time = 3.5
        save_game()
    else:
        begin_boss_cutscene(pending_boss)
    return true

func advance_prologue() -> void:
    cutscene_step += 1
    cutscene_elapsed = 0.0
    if cutscene_step >= 4: mode = "play"

func has_story_save() -> bool:
    return campaign_started and FileAccess.file_exists("user://deadworkshop_alpha_2_6_50_rooms.cfg")

func choose_story(action: int) -> void:
    if action == 3:
        mode = "menu"
        return
    if action == 2:
        start_opening(true)
        return
    if action == 1 and not has_story_save():
        return
    loading_new_game = action == 0
    loading_time = 0.0
    mode = "loading"

func enter_room() -> void:
    arsenal.live.clear()
    room_revision += 1
    hero_motion.reset(facing)
    camera_director.reset()
    story_prompt_alpha = 0.0
    story_prompt_label = ""
    boss_arena.reset()
    turret_visual.reset()
    beast_bosses.reset()
    factory_specials.reset()
    primary_special.clear()
    hero = Vector2(95, FLOOR)
    camera_x = clampf(hero.x, W / (2.0 * CAMERA_ZOOM), W - W / (2.0 * CAMERA_ZOOM))
    vel = Vector2.ZERO
    room_time = 0.0
    checkpoint_x = 95.0
    checkpoint_active = false
    enemy_enraged = false
    enemy_shot_spread = 0.0
    if not explored_sectors.has(room): explored_sectors.append(room)
    if boss_room():
        boss_intro_shown = true
        notice_text = "СТРАЖ: УКЛОНЯЙСЯ ОТ ПРЕДУПРЕЖДЕНИЙ"
        notice_time = 3.8
    enemy_alive = not defeated_rooms.has(room)
    var zone := room_sector(room)
    repair_clock = 0.0
    enemy_type = ACTIVE_ENEMIES[posmod(room - int(room/10),20)]
    boss_active = boss_room()
    if boss_active: enemy_type = LEGACY_BOSS_PROJECTILE_TYPES[(room * 3 + int(room / 5)) % LEGACY_BOSS_PROJECTILE_TYPES.size()]
    enemy_hp = enemy_max_health()
    enemy_x = 745.0 if boss_active else 670.0
    enemy_state = "patrol"
    dog_lunge_time = 0.0
    dog_lunge_hit = false
    enemy_attack_timer = 0.0
    enemy_attack_cooldown = 1.4
    enemy_dodge_timer = 0.0
    enemy_dodge_cooldown = 0.0
    enemy_projectiles.clear()
    player_discs.clear()
    attack_held = false
    attack_charge = 0.0
    charged_next = false
    damage_numbers.clear()
    debris_particles.clear()
    hero_trail.clear()
    fist_arc_time = 0.0
    boss_shockwaves.clear()
    boss_action = "idle"
    boss_telegraph = 0.0
    boss_cooldown = 1.4
    boss_stun = 0.0
    projectile_pending = false
    enemy_burst_left = 0
    enemy_burst_delay = 0.0
    projectile_directions.clear()
    shot_types.clear()
    enemy_strike_pending = false
    boss_charge_time = 0.0
    boss_mines.clear()
    boss_traps.clear()
    boss_attack_fx = 0.0
    boss_attack_kind = ""
    player_mines.clear()
    mine_fx.clear()
    attack = false
    attack_queued = false
    attack_time = 0.0
    attack_hit_pending = false
    attack_queued = false
    combat_hitstop = 0.0
    hero_hurt_time = 0.0
    hero_land_time = 0.0
    enemy_stagger = 0.0
    enemy_recovery = 0.0
    enemy_strike_fx = 0.0
    impact_time = 0.0
    enemy_death_time = 0.0
    octagon_burst = 0.0
    attack_cooldown = 0.0
    combo_window = 0.0
    shield_time = 0.0
    invulnerable = 0.0
    air_jumps = 0
    room_intro_time = 3.2
    platforms.clear()
    # One-way ledges, with gaps within the standard jump distance.
    if not boss_room():
        if room % 3 == 0:
            platforms.append(Rect2(215, 258, 135, 12))
            platforms.append(Rect2(415, 218, 125, 12))
            platforms.append(Rect2(620, 260, 125, 12))
        elif room % 3 == 1:
            platforms.append(Rect2(260, 250, 145, 12))
            platforms.append(Rect2(495, 205, 110, 12))
            platforms.append(Rect2(690, 258, 105, 12))
        else:
            platforms.append(Rect2(185, 265, 110, 12))
            platforms.append(Rect2(355, 220, 140, 12))
            platforms.append(Rect2(575, 258, 145, 12))
    hazards.clear()
    var hazard_count := 1 if room == 0 else 3 if room % 8 >= 6 else 2
    for i in range(hazard_count):
        hazards.append({"x": 325.0 + float(i) * 205.0 + float(room % 2) * 18.0, "phase": float(i) * 1.7 + float(room) * 0.65, "kind": (i + room) % 3})
    turrets.clear()
    loot_items.clear()
    for i in range(3):
        var identifier := "%d:%d" % [room, i]
        if not looted_ids.has(identifier):
            var loot_x := 265.0 + float(i) * 230.0
            var loot_y := FLOOR - 48.0 - (16.0 if i == 1 else 0.0)
            if not boss_room() and i == 1 and platforms.size() > 1:
                loot_x = platforms[1].get_center().x
                loot_y = platforms[1].position.y - 35.0
            loot_items.append({"id": identifier, "x": loot_x, "y": loot_y})
    if not is_endless_mode() and not boss_room() and room > 0 and room % 10 == 7:
        enemy_alive = false
        hazards.clear()
        var rest_id := "rest:%d" % room
        if not looted_ids.has(rest_id):
            health = mini(max_health(), health + 35)
            med_potions = mini(5, med_potions + 1)
            looted_ids.append(rest_id)
        checkpoint_active = true
        checkpoint_x = 95.0
        notice_text = "КОМНАТА ОТДЫХА: +35 ЗДОРОВЬЯ"
        notice_time = 3.0
    if not is_endless_mode() and room >= BRANCH_EXT_START and (room - BRANCH_EXT_START) % BRANCH_LENGTH == BRANCH_LENGTH - 1:
        var reward_id := "secret:%d" % room
        if not looted_ids.has(reward_id):
            var saved_profile := preload("res://scripts/endless_profile.gd").load_profile()
            saved_profile["bolts"] = int(saved_profile.get("bolts", 0)) + 5
            if preload("res://scripts/endless_profile.gd").save_profile(saved_profile) == OK:
                campaign_shop_profile = saved_profile
                looted_ids.append(reward_id)
                notice_text = "ТАЙНИК: +5 БОЛТОВ"
                notice_time = 3.0
    save_game()

func _process(delta: float) -> void:
    if (mode == "play" and paused) or (settings_from_pause and mode in ["settings", "controls"]):
        queue_redraw()
        return
    elapsed += delta
    fist_arc_time = maxf(0.0, fist_arc_time - delta)
    if mode == "play" and not paused:
        visual_motion = move_toward(visual_motion, clampf(absf(vel.x) / 260.0, 0.0, 1.0), delta * 5.0)
        visual_lean = lerpf(visual_lean, clampf(vel.x / 260.0, -1.0, 1.0) * 0.035, 1.0 - exp(-7.0 * delta))
    menu_flash = maxf(0.0, menu_flash - delta)
    parry_window = maxf(0.0, parry_window - delta)
    parry_cooldown = maxf(0.0, parry_cooldown - delta)
    slow_motion = maxf(0.0, slow_motion - delta)
    pickup_streak_timer = maxf(0.0, pickup_streak_timer - delta)
    if pickup_streak_timer <= 0.0: pickup_streak = 0
    for i in range(damage_numbers.size() - 1, -1, -1):
        var dn: Dictionary = damage_numbers[i]
        dn["y"] = float(dn["y"]) - delta * 52.0
        dn["t"] = float(dn["t"]) - delta
        if float(dn["t"]) <= 0.0: damage_numbers.remove_at(i)
        else: damage_numbers[i] = dn
    for i in range(debris_particles.size() - 1, -1, -1):
        var dp: Dictionary = debris_particles[i]
        dp["p"] = Vector2(dp["p"]) + Vector2(dp["v"]) * delta
        dp["v"] = Vector2(dp["v"]) + Vector2(0, 160) * delta
        dp["t"] = float(dp["t"]) - delta
        if float(dp["t"]) <= 0.0: debris_particles.remove_at(i)
        else: debris_particles[i] = dp
    for i in range(footstep_fx.size() - 1, -1, -1):
        var fx: Dictionary = footstep_fx[i]
        fx["t"] = float(fx["t"]) - delta
        if float(fx["t"]) <= 0.0: footstep_fx.remove_at(i)
        else: footstep_fx[i] = fx
    if mode == "menu" and menu_pending >= 0 and menu_flash <= 0.0:
        var action := menu_pending
        menu_pending = -1
        if action == 0:
            story_selection = 0
            mode = "story_menu"
        elif action == 1: get_tree().change_scene_to_file("res://endless.tscn")
        elif action == 2: get_tree().change_scene_to_file("res://shop.tscn")
        elif action == 3:
            settings_from_pause = false
            settings_selection = 0
            mode = "settings"
        elif action == 4: get_tree().quit()
    if mode == "loading":
        loading_time += delta
        if loading_time >= 1.1:
            start_game(loading_new_game)
    octagon_burst = maxf(0.0, octagon_burst - delta)
    mine_cooldown = maxf(0.0, mine_cooldown - delta)
    notice_time = maxf(0.0, notice_time - delta)
    room_intro_time = maxf(0.0, room_intro_time - delta)
    screen_shake = maxf(0.0, screen_shake - delta * 3.0)
    for i in range(mine_fx.size() - 1, -1, -1):
        var effect := mine_fx[i]
        effect.y -= delta
        if effect.y <= 0.0: mine_fx.remove_at(i)
        else: mine_fx[i] = effect
    invulnerable = maxf(0.0, invulnerable - delta)
    enemy_flash = maxf(0.0, enemy_flash - delta)
    defeat_fx = maxf(0.0, defeat_fx - delta)
    enemy_death_time = maxf(0.0, enemy_death_time - delta)
    hit_fx = maxf(0.0, hit_fx - delta)
    dash_time = maxf(0.0, dash_time - delta)
    dash_cooldown = maxf(0.0, dash_cooldown - delta)
    shield_time = maxf(0.0, shield_time - delta)
    shield_cooldown = maxf(0.0, shield_cooldown - delta)
    pulse_cooldown = maxf(0.0, pulse_cooldown - delta)
    pulse_fx = maxf(0.0, pulse_fx - delta)
    boss_flash = maxf(0.0, boss_flash - delta)
    if mode == "cutscene" or mode == "prologue":
        var previous_cutscene_time := cutscene_elapsed
        cutscene_elapsed += delta
        if mode == "cutscene" and cutscene_boss == 1 and cutscene_step == 2:
            if previous_cutscene_time < 3.1 and cutscene_elapsed >= 3.1: play_sfx(sfx_repair)
            if previous_cutscene_time < 4.4 and cutscene_elapsed >= 4.4: play_sfx(sfx_zap)
        if cutscene_elapsed >= CUTSCENE_STEP_TIME:
            if mode == "prologue": advance_prologue()
            else: advance_boss_cutscene()
    if mode == "ending":
        ending_time += delta
        final_stage = mini(int(ending_time / 4.0), 3)
    if mode == "play" and not paused:
        room_time += delta
        if dash_time > 0.0 and int(elapsed * 25.0) % 2 == 0:
            hero_trail.append(hero)
        if hero_trail.size() > 8: hero_trail.pop_front()
        if dash_time <= 0.0 and hero_trail.size() > 0: hero_trail.pop_front()
    if mode == "play" and not paused:
        var camera_target := hero.x
        if recovery_stage > 0:
            var focus_x := recovery_x if recovery_stage == 1 else STATION_X
            if absf(hero.x - focus_x) < 150.0: camera_target = lerpf(hero.x, focus_x, 0.18)
        var left_limit := W / (2.0 * CAMERA_ZOOM) if previous_corridor_room(room) < 0 else -W
        var right_limit := W - W / (2.0 * CAMERA_ZOOM) if next_corridor_room(room) < 0 else W * 2.0
        camera_x = camera_director.update(delta, camera_x, camera_target, vel.x, left_limit, right_limit)
        if story_interaction_available():
            story_prompt_label = "ОБЫСКАТЬ  •  E" if recovery_stage == 1 else "СТАНОК  •  E"
        story_prompt_alpha = move_toward(story_prompt_alpha, 1.0 if story_interaction_available() else 0.0, delta * 5.0)
    queue_redraw()

func _physics_process(delta: float) -> void:
    if mode != "play" or paused or map_visible or inventory_visible:
        return
    if combat_hitstop > 0.0:
        combat_hitstop = maxf(0.0, combat_hitstop - delta)
        return
    energy_recovery_delay = maxf(0.0, energy_recovery_delay - delta)
    if energy_recovery_delay <= 0.0: energy = minf(max_energy(), energy + 10.0 * delta)
    update_player_combat(delta)
    if mode != "play": return
    update_player_discs(delta)
    if mode != "play": return
    arsenal.tick(self,delta)
    if mode != "play": return
    if attack_held and can_charge_attack():
        attack_charge = minf(CHARGE_SECONDS, attack_charge + delta)
    vision_time = maxf(0.0, vision_time - delta)
    vision_cooldown = maxf(0.0, vision_cooldown - delta)
    jump_buffer = maxf(0.0, jump_buffer - delta)
    if mode != "play": return
    if beast_bosses.grip:
        vel.x = 0.0
    var direction := 0.0 if beast_bosses.grip else joystick_axis
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): direction -= 1.0
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): direction += 1.0
    direction += Input.get_axis("ui_left", "ui_right")
    direction = clampf(direction, -1.0, 1.0)
    if beast_bosses.grip or factory_specials.player_restrained(): direction = 0.0
    if absf(direction) > 0.05 and attack_time <= 0.0: facing = 1 if direction > 0 else -1
    var target_speed := direction * (310.0 if has_implant("legs", 3) else 260.0)
    if hero_hurt_time > 0.0:
        vel.x = move_toward(vel.x, 0.0, 420.0 * delta)
    else:
        vel.x = move_toward(vel.x, target_speed, (2100.0 if direction != 0 else 2500.0) * delta)
    if attack_time > 0.0:
        vel.x *= 0.75
        if attack_time < attack_duration * 0.66 and attack_time > attack_duration * 0.38:
            vel.x += float(attack_facing) * 55.0
    if dash_time > 0.0: vel.x = facing * (550.0 + 90.0 * implant_level("legs"))
    if factory_specials.player_restrained():
        vel.x = 0.0
        dash_time = 0.0
    var gravity := 1450.0 if vel.y < 0.0 and not Input.is_key_pressed(KEY_SPACE) and not jump_held else 1050.0
    vel.y += gravity * delta
    if Input.is_action_just_pressed("ui_accept"): jump = true
    if factory_specials.player_restrained():
        jump = false
        jump_buffer = 0.0
    if jump: jump_buffer = 0.16
    jump = false
    if hero_is_grounded(): coyote_time = 0.13
    else: coyote_time = maxf(0.0, coyote_time - delta)
    if jump_buffer > 0.0 and coyote_time > 0.0:
        vel.y = -490.0
        jump_buffer = 0.0
        coyote_time = 0.0
    elif jump_buffer > 0.0 and has_implant("legs", 3) and air_jumps < 1 and not hero_is_grounded():
        vel.y = -430.0
        air_jumps += 1
        jump_buffer = 0.0
        pulse_fx = maxf(pulse_fx, 0.12)
    var previous_foot_y := hero.y
    var previous_dash_x := hero.x
    hero += vel * delta
    if dash_time > 0.0 and implant_level("legs") >= 3:
        var dash_revision := room_revision
        damage_dash_targets(previous_dash_x, hero.x)
        if room_revision != dash_revision or mode != "play": return
    if vel.y >= 0.0:
        for ledge in platforms:
            if hero.x >= ledge.position.x - 8.0 and hero.x <= ledge.end.x + 8.0 and previous_foot_y <= ledge.position.y + 7.0 and hero.y >= ledge.position.y:
                if vel.y > 180.0: hero_land_time = 0.16
                hero.y = ledge.position.y
                vel.y = 0.0
                break
    if hero.y > FLOOR:
        if vel.y > 180.0: hero_land_time = 0.16
        hero.y = FLOOR
        vel.y = 0.0
    if hero_is_grounded(): air_jumps = 0
    var can_leave := not enemy_alive and turrets.is_empty() and recovery_stage == 0
    if not can_leave:
        hero.x = clampf(hero.x, 25.0, W - 25.0)
    else:
        if previous_corridor_room(room) < 0:
            hero.x = maxf(hero.x, 25.0)
        if next_corridor_room(room) < 0 and room != MAIN_ROOMS - 1:
            hero.x = minf(hero.x, W - 25.0)
    var press_inset: float = factory_specials.press_inset()
    if press_inset > 0.0: hero.x = clampf(hero.x, press_inset + 25.0, W - press_inset - 25.0)
    # Advance visual gait only by distance actually travelled after collision.
    var actual_distance := absf(hero.x - previous_dash_x)
    var previous_step := hero_step
    if hero_is_grounded() and dash_time <= 0.0 and attack_time <= 0.0 and not block_held and hero_hurt_time <= 0.0:
        hero_step += actual_distance / 24.0
    hero_motion.advance(delta, actual_distance, vel.x, facing, hero_is_grounded(), attack_time > 0.0 or block_held or hero_hurt_time > 0.0 or dash_time > 0.0)
    if absf(vel.x) > 85.0 and hero_is_grounded() and int(hero_step * 2.0) != int(previous_step * 2.0):
        footstep_fx.append({"p": Vector2(hero.x, hero.y), "t": 0.3})
    if not checkpoint_active and hero.x > 470.0:
        checkpoint_active = true
        checkpoint_x = 470.0
        notice_text = "КОНТРОЛЬНАЯ ТОЧКА АКТИВИРОВАНА"
        notice_time = 1.8
        play_sfx(sfx_pickup)
    var active_revision := room_revision
    update_level_systems(delta)
    factory_specials.update_effects(self, delta)
    if room_revision != active_revision or mode != "play": return
    turret_visual.update(turrets, delta)
    if enemy_alive and boss_active:
        update_guardian(delta)
    elif enemy_alive:
        update_regular_enemy(delta)
    if room_revision != active_revision or mode != "play": return
    for i in range(enemy_projectiles.size() - 1, -1, -1):
        var projectile := enemy_projectiles[i]
        projectile.x += projectile_directions[i] * (230.0 + float(enemy_type) * 9.0) * delta
        enemy_projectiles[i] = projectile
        if projectile.distance_to(hero + Vector2(0, -44)) < 24.0:
            enemy_projectiles.remove_at(i)
            projectile_directions.remove_at(i)
            shot_types.remove_at(i)
            apply_damage(projectile.x)
            if room_revision != active_revision or mode != "play": return
            if enemy_projectiles.is_empty(): break
        elif projectile.x < 0.0 or projectile.x > W:
            enemy_projectiles.remove_at(i)
            projectile_directions.remove_at(i)
            shot_types.remove_at(i)
    if attack:
        attack = false
        if attack_cooldown > 0.0:
            attack_queued = true
        else:
            perform_octagon_attack()
    if attack_queued and attack_cooldown <= 0.0:
        attack_queued = false
        perform_octagon_attack()
    if hero.x < 0.0 and can_leave and previous_corridor_room(room) >= 0:
        move_corridor(-1)
        return
    if hero.x >= W and can_leave:
        if room == MAIN_ROOMS - 1 and not is_endless_mode():
            mode = "ending"
            ending_time = 0.0
            final_stage = 0
            save_game()
        elif next_corridor_room(room) >= 0:
            move_corridor(1)
            return


func perform_octagon_attack() -> void:
    if attack_time > 0.0 or hero_hurt_time > 0.0 or block_held or factory_specials.player_restrained(): return
    var wants_special := charged_next and can_charge_attack()
    if weapon_index >= 0 and wants_special and float(weapon_special_cooldowns[weapon_index]) > 0.0:
        wants_special = false
    var cost := 0.0
    match weapon_index:
        0: cost = 10.0 if wants_special else 4.0
        1: cost = 25.0 if wants_special else 10.0
        2: cost = 5.0
        4: cost = 30.0
    if energy < cost:
        charged_next = false
        notice_text = "НЕДОСТАТОЧНО ЭНЕРГИИ"
        notice_time = 1.2
        return
    energy -= cost
    if cost > 0.0: energy_recovery_delay = 0.8
    play_sfx(weapon_attack_sound(weapon_index))
    combo_step = (combo_step + 1) % 3 if combo_window > 0.0 else 0
    if weapon_index == 2:
        fist_combo_step = (fist_combo_step + 1) % 5 if combo_window > 0.0 else 0
    else:
        fist_combo_step = 0
    attack_weapon_index = weapon_index
    current_critical = rng.randf() < minf(1.0, 0.05 + 0.20 * implant_level("neck"))
    if current_critical:
        notice_text = "КРИТИЧЕСКИЙ УДАР"
        notice_time = 0.8
    var selected_weapon := WeaponCatalog.get_weapon(attack_weapon_index)
    attack_duration = (0.40 if combo_step == 2 else 0.32) if selected_weapon.is_empty() else float(selected_weapon["duration"])
    attack_time = attack_duration
    attack_cooldown = attack_duration + (0.035 / 3.0 if attack_weapon_index == 2 else 0.035)
    combo_window = attack_duration + 0.40
    attack_facing = facing
    attack_hit_pending = true
    current_charged = charged_next and can_charge_attack()
    if attack_weapon_index >= 0 and current_charged:
        if float(weapon_special_cooldowns[attack_weapon_index]) > 0.0:
            current_charged = false
            notice_text = "СПЕЦПРИЁМ ПЕРЕЗАРЯЖАЕТСЯ"
            notice_time = 1.0
        else:
            weapon_special_cooldowns[attack_weapon_index] = float(selected_weapon["special_cooldown"])
    charged_next = false
    attack_burst_charged = combo_step == 2

func update_player_combat(delta: float) -> void:
    for i in range(weapon_special_cooldowns.size()):
        weapon_special_cooldowns[i] = maxf(0.0, float(weapon_special_cooldowns[i]) - delta)
    weapon_fx_timer = maxf(0.0, weapon_fx_timer - delta)
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    combo_window = maxf(0.0, combo_window - delta)
    hero_hurt_time = maxf(0.0, hero_hurt_time - delta)
    hero_land_time = maxf(0.0, hero_land_time - delta)
    enemy_stagger = maxf(0.0, enemy_stagger - delta)
    enemy_recovery = maxf(0.0, enemy_recovery - delta)
    enemy_strike_fx = maxf(0.0, enemy_strike_fx - delta)
    impact_time = maxf(0.0, impact_time - delta)
    attack_time = maxf(0.0, attack_time - delta)
    # Exactly one collision test when the drawn swing reaches contact.
    if attack_hit_pending and attack_time <= attack_duration * 0.62:
        attack_hit_pending = false
        if attack_weapon_index == 2:
            fist_arc_time = 0.13
            fist_arc_step = combo_step
            fist_arc_facing = attack_facing
        resolve_octagon_hit()

func resolve_octagon_hit() -> void:
    if attack_weapon_index >= 0:
        resolve_weapon_hit()
        return
    var burst := combo_step == 2
    octagon_burst = 0.30 if burst else 0.0
    octagon_burst_strength = 1.4 if attack_burst_charged else 1.0
    var forward_range := 98.0 if has_cyber_arm() else 84.0
    var hit_range := 128.0 if burst and attack_burst_charged else 106.0
    var delta_x := enemy_x - hero.x
    var in_front := delta_x * float(attack_facing) >= -10.0 and delta_x * float(attack_facing) <= forward_range
    if boss_active: beast_bosses.hit_minions(self, hit_range if burst else forward_range, burst, attack_damage(10 if current_charged else 5))
    var landed := false
    if enemy_alive and hero.y > FLOOR - 125.0 and ((burst and absf(delta_x) <= hit_range) or in_front):
        impact_pos = Vector2(enemy_x, FLOOR - 58)
        impact_time = 0.22
        var damage := attack_damage(10 if current_charged else 5)
        damage_enemy(damage)
        if not boss_active:
            enemy_x = clampf(enemy_x + float(attack_facing) * 17.0, 300.0, 880.0)
        landed = true
    for i in range(turrets.size() - 1, -1, -1):
        var tx := float(turrets[i]["x"]) - hero.x
        if hero.y > FLOOR - 125.0 and ((burst and absf(tx) <= hit_range) or (tx * float(attack_facing) >= -10.0 and tx * float(attack_facing) <= forward_range)):
            impact_pos = Vector2(float(turrets[i]["x"]), FLOOR - 65)
            impact_time = 0.22
            hit_turret(i, attack_damage(10 if current_charged else 5))
            landed = true
    if landed:
        combat_hitstop = 0.065 if burst else 0.035
        screen_shake = maxf(screen_shake, 0.65 if burst else 0.22)
        hit_fx = maxf(hit_fx, 0.14)

func weapon_target_in_range(dx: float, reach: float, area: bool) -> bool:
    if area: return absf(dx) <= reach
    return dx * float(attack_facing) >= -10.0 and dx * float(attack_facing) <= reach

func resolve_weapon_hit() -> void:
    var data := WeaponCatalog.get_weapon(attack_weapon_index)
    if data.is_empty(): return
    var special := current_charged
    var area := (special and str(data["special_type"]) == "area") or (not special and str(data["id"]) == "hammer")
    var reach := float(data["special_radius"]) if special and area else float(data["special_range"]) if special else float(data["reach"])
    var base_damage := int(data["special_damage"]) if special else int(data["damage"])
    var damage := attack_damage(base_damage)
    if boss_active and attack_weapon_index != 4: beast_bosses.hit_minions(self, reach, area, damage)
    if attack_weapon_index == 4:
        player_discs.append({"pos": hero + Vector2(float(attack_facing) * 32.0, -50.0), "dir": float(attack_facing), "damage": base_damage, "multiplier": attack_multiplier(), "remaining": 320.0, "special": special})
        return
    var landed := false
    if special:
        weapon_fx_radius = reach
        weapon_fx_timer = 0.28
    if enemy_alive and hero.y > FLOOR - 125.0 and weapon_target_in_range(enemy_x - hero.x, reach, area):
        impact_pos = Vector2(enemy_x, FLOOR - 58)
        impact_time = 0.22
        var before_hit_revision := room_revision
        damage_enemy(damage)
        if mode != "play" or room_revision != before_hit_revision: return
        if not boss_active and enemy_alive:
            enemy_stagger = maxf(enemy_stagger, float(data["stagger_seconds"]))
        landed = true
    for i in range(turrets.size() - 1, -1, -1):
        if hero.y > FLOOR - 125.0 and weapon_target_in_range(float(turrets[i]["x"]) - hero.x, reach, area):
            hit_turret(i, damage)
            landed = true
    if landed:
        combat_hitstop = 0.035
        screen_shake = maxf(screen_shake, 0.25 if not special else 0.55)
        hit_fx = maxf(hit_fx, 0.14)

func magnetize_enemies(impact_x: float) -> int:
    if not enemy_alive or absf(enemy_x - impact_x) > 150.0: return 0
    var old_x := enemy_x
    enemy_x = clampf(move_toward(enemy_x, hero.x, 70.0), 300.0, 880.0)
    return 1 if absf(enemy_x - old_x) > 0.01 else 0

func apply_disc_area(impact_x: float, base_damage: int, pulled: int, multiplier: float = 1.0) -> void:
    var amount := roundi(float(base_damage + 15 * pulled) * multiplier)
    if boss_active: beast_bosses.hit_minions(self, pulse_radius(), true, amount)
    if enemy_alive and absf(enemy_x - impact_x) <= 150.0:
        var revision := room_revision
        damage_enemy(amount)
        if mode != "play" or room_revision != revision: return
    for i in range(turrets.size() - 1, -1, -1):
        if absf(float(turrets[i]["x"]) - impact_x) <= 150.0:
            hit_turret(i, amount)

func update_player_discs(delta: float) -> void:
    for i in range(player_discs.size() - 1, -1, -1):
        var disc: Dictionary = player_discs[i]
        var old_pos: Vector2 = disc["pos"]
        var direction: float = float(disc["dir"])
        var step := minf(480.0 * delta, float(disc["remaining"]))
        var nearest := step + 21.0
        var target := -2 # -2 no hit, -1 enemy, >=0 turret
        if enemy_alive and absf(old_pos.y - (FLOOR - 50.0)) < 48.0:
            var distance := (enemy_x - old_pos.x) * direction
            if distance >= 0.0 and distance <= step + 20.0:
                nearest = distance
                target = -1
        for j in range(turrets.size()):
            if absf(old_pos.y - (FLOOR - 50.0)) >= 48.0: continue
            var distance := (float(turrets[j]["x"]) - old_pos.x) * direction
            if distance >= 0.0 and distance <= step + 20.0 and distance < nearest:
                nearest = distance
                target = j
        if target != -2:
            player_discs.remove_at(i)
            var impact_x := enemy_x if target == -1 else float(turrets[target]["x"])
            var bonus := magnetize_enemies(impact_x)
            apply_disc_area(impact_x, int(disc["damage"]), bonus, float(disc.get("multiplier", 1.0)))
            continue
        disc["pos"] = old_pos + Vector2(direction * step, 0.0)
        disc["remaining"] = float(disc["remaining"]) - step
        if float(disc["remaining"]) <= 0.0 or float(disc["pos"].x) < 0.0 or float(disc["pos"].x) > W:
            player_discs.remove_at(i)
        else:
            player_discs[i] = disc

func release_held_attack() -> void:
    if attack_held and mode == "play" and not paused and not map_visible and not inventory_visible:
        charged_next = can_charge_attack() and attack_charge >= CHARGE_SECONDS
        attack = true
    attack_held = false
    attack_charge = 0.0

func update_enemy_burst(delta: float) -> void:
    if enemy_burst_left <= 0: return
    if not enemy_alive or boss_active or enemy_stagger > 0.0:
        enemy_burst_left = 0
        return
    enemy_burst_delay -= delta
    if enemy_burst_delay <= 0.0:
        enemy_projectiles.append(Vector2(enemy_x + enemy_burst_direction * 36.0, FLOOR - 48.0))
        projectile_directions.append(enemy_burst_direction)
        shot_types.append(enemy_type)
        enemy_burst_left -= 1
        enemy_burst_delay = 0.22
        enemy_strike_fx = 0.20

func update_regular_enemy(delta: float) -> void:
    if group_has(FactoryEnemies.MEDIC):
        repair_clock += delta
        if repair_clock >= 3.0:
            repair_clock = 0.0
            repair_group()
    if enemy_type in factory_specials.TYPES:
        if int(primary_special.get("type", -1)) != enemy_type:
            primary_special = {"type": enemy_type, "x": enemy_x, "cooldown": enemy_attack_cooldown, "facing": enemy_direction, "primary": true}
        primary_special["x"] = enemy_x
        var special_revision := room_revision
        factory_specials.update_robot(self, primary_special, delta)
        if room_revision != special_revision or mode != "play": return
        enemy_x = float(primary_special.get("x", enemy_x))
        enemy_direction = float(primary_special.get("facing", enemy_direction))
        enemy_attack_timer = float(primary_special.get("windup", 0.0))
        enemy_attack_duration = float(primary_special.get("max_windup", 1.0))
        enemy_strike_fx = float(primary_special.get("strike", 0.0))
        enemy_state = "windup" if enemy_attack_timer > 0.0 else "recover" if float(primary_special.get("stun", 0.0)) > 0.0 else "chase"
        return
    enemy_anim += delta
    if enemy_type == 2 and dog_lunge_time > 0.0:
        if enemy_stagger > 0.0:
            dog_lunge_time = 0.0
            enemy_state = "hurt"
            return
        dog_lunge_time = maxf(0.0, dog_lunge_time - delta)
        enemy_x = clampf(enemy_x + dog_lunge_direction * 240.0 * delta, 300.0, 880.0)
        enemy_state = "strike"
        if not dog_lunge_hit and absf(hero.x - enemy_x) < 60.0 and hero.y > FLOOR - 105.0:
            dog_lunge_hit = true
            apply_damage(enemy_x)
        return
    var distance := hero.x - enemy_x
    var kind := enemy_type % 5
    var spec: Array = FactoryEnemies.get_data(enemy_type)
    enemy_dodge_cooldown = maxf(0.0, enemy_dodge_cooldown - delta)
    if enemy_dodge_timer > 0.0:
        enemy_dodge_timer = maxf(0.0, enemy_dodge_timer - delta)
        enemy_x = clampf(enemy_x + enemy_dodge_direction * 165.0 * delta, 300.0, 880.0)
        enemy_state = "dodge"
        return
    if enemy_recovery<=0 and difficulty >= 1 and enemy_dodge_cooldown <= 0.0 and attack_time > attack_duration * 0.65 and absf(distance) < 155.0 and enemy_attack_timer <= 0.0 and enemy_stagger <= 0.0:
        enemy_dodge_cooldown = 2.8 if difficulty == 1 else 1.8
        if rng.randf() < (0.35 if difficulty == 1 else 0.65):
            enemy_dodge_direction = -1.0 if distance > 0.0 else 1.0
            enemy_dodge_timer = 0.28
            enemy_state = "dodge"
            return
    enemy_enraged = enemy_hp <= maxi(1, int(enemy_max_health() / 2))
    var detection := float(spec[5]) + (65.0 if enemy_enraged else 0.0)
    if enemy_stagger > 0.0:
        enemy_state = "hurt"
        return
    if enemy_attack_timer > 0.0:
        enemy_attack_timer = maxf(0, enemy_attack_timer-delta)
        enemy_state = "windup"
        if enemy_attack_timer <= 0:
            arsenal.fire(enemy_type,enemy_x,enemy_direction,hero.x)
            enemy_state = "strike"
            enemy_strike_fx = .25
            enemy_recovery = arsenal.DURATION[enemy_type] if enemy_type in arsenal.MOUNT else minf(.75,arsenal.DURATION[enemy_type])
            projectile_pending = false
            enemy_strike_pending = false
        return
    if enemy_recovery > 0.0:
        enemy_state = "recover"
        return
    enemy_attack_cooldown = maxf(0.0, enemy_attack_cooldown - delta)
    enemy_state = "chase" if absf(distance) < detection and hero.y > FLOOR - 115 else "patrol"
    if enemy_state == "chase":
        if absf(distance) > 4: enemy_direction = signf(distance)
        var ranged := int(spec[6]) > 0 and not (enemy_type in [22, 23] and absf(distance) < 95.0)
        var reach := float(spec[3]) if ranged or enemy_type not in [22, 23] else 95.0
        if absf(distance) < reach and enemy_attack_cooldown <= 0.0:
            enemy_attack_duration = maxf(0.25, float(spec[0]) - (0.06 if enemy_enraged else 0.0))
            enemy_attack_timer = enemy_attack_duration
            enemy_attack_cooldown = float(spec[1]) * (0.75 if enemy_enraged else 1.0)
            projectile_pending = ranged
            enemy_strike_pending = not ranged
            enemy_state = "windup"
        elif ranged and absf(distance) < 120.0:
            # Retreat only while cooling down; preserve the firing direction.
            enemy_x -= enemy_direction * 48.0 * delta
        elif absf(distance) > (160.0 if ranged else 73.0):
            var speed := float(spec[2]) * (1.25 if enemy_enraged else 1.0)
            if kind == 1 and absf(distance) > 150.0:
                speed *= 1.22
            enemy_x += enemy_direction * speed * delta
    else:
        enemy_patrol += delta
        enemy_direction = 1.0 if sin(enemy_patrol * 0.8) > 0 else -1.0
        enemy_x += enemy_direction * 18 * delta
    enemy_x = clampf(enemy_x, 300, 880)

func use_parry() -> void:
    if paused: return
    factory_specials.block_pressed(self)
    if parry_cooldown > 0.0: return
    parry_window = 0.24
    parry_cooldown = 1.35
    play_sfx(sfx_shield)

func use_shield() -> void:
    if paused or shield_cooldown > 0.0: return
    play_sfx(sfx_shield)
    shield_time = 1.7
    shield_cooldown = 6.0

func use_vision() -> void:
    if paused or not has_implant("eyes", 2) or vision_time > 0.0 or vision_cooldown > 0.0: return
    vision_time = 30.0 + 5.0 * implant_level("eyes")
    vision_cooldown = 60.0
    notice_text = "КИБЕР-ЗРЕНИЕ: %d С" % int(vision_time)
    notice_time = 2.0

func begin_pulse_hold(index: int) -> void:
    if mode != "play" or paused or map_visible or inventory_visible or not has_implant("back", 1) or pulse_cooldown > 0.0 or pulse_held: return
    pulse_held = true
    pulse_touch_index = index

func release_pulse_hold() -> void:
    if not pulse_held: return
    pulse_held = false
    pulse_touch_index = -1
    use_pulse()

func pulse_hits_point(point: Vector2) -> bool:
    return point.distance_to(hero + Vector2(0, -48)) <= pulse_radius()

func block_pose_for_weapon(index: int) -> int:
    match index:
        0: return 3 # raised blade
        1: return 3 # braced hammer
        2: return 4 # raised cyber fists
        4: return 4 # launcher held across the body
        _: return 3 # wrench guard

func use_pulse() -> void:
    if mode != "play" or paused or map_visible or inventory_visible or not has_implant("back", 1) or pulse_cooldown > 0.0: return
    play_sfx(sfx_zap)
    pulse_cooldown = 4.5 - 0.5 * implant_level("back")
    pulse_fx = 0.45
    if boss_active: beast_bosses.hit_minions(self, pulse_radius(), true, pulse_damage())
    if enemy_alive and pulse_hits_point(Vector2(enemy_x, FLOOR - 48)):
        damage_enemy(pulse_damage())
    for i in range(turrets.size() - 1, -1, -1):
        if pulse_hits_point(Vector2(float(turrets[i]["x"]), FLOOR - 48)):
            hit_turret(i, pulse_damage())

func incoming_damage_value() -> int:
    return [10, 15, 20][difficulty]

func apply_damage(source_x: float, damage_override: int = -1, ignore_guard: bool = false) -> void:
    if shield_time > 0.0 and not ignore_guard: return
    if parry_window > 0.0 and not ignore_guard:
        parry_window = 0.0
        perfect_parries += 1
        pulse_fx = 0.23
        play_sfx(sfx_hit)
        if enemy_alive and absf(source_x - enemy_x) < 130.0: damage_enemy(1)
        damage_numbers.append({"x": hero.x, "y": hero.y - 125, "t": 0.9, "text": "ПАРИРОВАНИЕ"})
        return
    if block_held and not ignore_guard: return
    if invulnerable > 0.0:
        return
    play_sfx(sfx_hurt)
    var incoming_damage: int = incoming_damage_value() if damage_override < 0 else damage_override
    if damage_override < 0 and group_has(FactoryEnemies.POWER): incoming_damage = ceili(incoming_damage*1.3)
    health -= incoming_damage
    hero_hurt_time = 0.28
    attack_time = 0.0
    attack_hit_pending = false
    attack_queued = false
    attack_held = false
    attack_charge = 0.0
    charged_next = false
    damage_numbers.append({"x": hero.x, "y": hero.y - 120, "t": 0.8, "text": "-%d HP" % incoming_damage})
    vel.x = 230.0 if hero.x > source_x else -230.0
    vel.y = -170.0
    invulnerable = 1.05
    screen_shake = 1.0
    if health <= 0:
        deaths += 1
        health = max_health()
        var respawn_x := checkpoint_x
        var respawn_active := checkpoint_active
        enter_room()
        if respawn_active:
            hero.x = respawn_x
            checkpoint_x = respawn_x
            checkpoint_active = true
            notice_text = "ВОССТАНОВЛЕНИЕ НА КОНТРОЛЬНОЙ ТОЧКЕ"
            notice_time = 2.0

func _notification(what: int) -> void:
    if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
        touches.clear()
        joystick_touch_index = -1
        joystick_axis = 0.0
        joystick_knob = Vector2.ZERO
        block_touch_index = -1
        block_held = false
        pulse_held = false
        pulse_touch_index = -1
        attack_touch_index = -1
        attack_held = false
        attack_charge = 0.0
        charged_next = false
        jump_held = false

func _input(event: InputEvent) -> void:
    if mode == "controls":
        edit_controls_input(event)
        return
    if event is InputEventScreenTouch:
        if event.pressed:
            touches[event.index] = event.position
            var p: Vector2 = event.position * Vector2(W, H) / get_viewport_rect().size
            if mode == "menu":
                # Transparent hit areas over the painted menu buttons.
                for i in range(menu_buttons.size()):
                    if menu_buttons[i].has_point(p):
                        menu_selection = i
                        menu_flash = 0.16
                        menu_pending = i
                        break
            elif mode == "story_menu":
                for i in range(story_buttons.size()):
                    if story_buttons[i].has_point(p):
                        story_selection = i
                        choose_story(i)
                        break
            elif mode == "opening_demo":
                if Rect2(850, 0, 110, 52).has_point(p): cinematics.finish(true)
                elif Rect2(752, 0, 98, 52).has_point(p): cinematics.toggle_pause()
            elif mode == "play":
                if paused:
                    for i in range(PAUSE_BUTTONS.size()):
                        if PAUSE_BUTTONS[i].has_point(p):
                            pause_selection = i
                            pause_action(i)
                            break
                elif inventory_visible:
                    if Rect2(205, 350, 550, 51).has_point(p):
                        cycle_weapon()
                    else:
                        inventory_visible = false
                elif map_visible:
                    if is_endless_mode() or not handle_map_tap(p): map_visible = false
                elif Rect2(325, 84, 166, 38).has_point(p) and branch_destination(room) >= 0:
                    travel_branch()
                elif STORY_BUTTON.has_point(p) and story_interaction_available():
                    interact_story()
                elif hit_control(p, PAD_CENTER, 78.0) and joystick_touch_index == -1:
                    joystick_touch_index = event.index
                elif hit_control(p, ACTION_ATTACK, 51.0) and not block_held:
                    attack_held = true
                    attack_touch_index = event.index
                    attack_charge = 0.0
                elif hit_control(p, ACTION_JUMP, 47.0):
                    beast_bosses.jump_pressed()
                    jump = true
                    jump_held = true
                elif hit_control(p, SKILL_SHIELD, 30.0):
                    begin_pulse_hold(event.index)
                elif hit_control(p, SKILL_DASH, 35.0):
                    use_dash()
                elif hit_control(p, SKILL_PULSE, 35.0):
                    use_vision()
                elif hit_control(p, QUICK_HP, 30.0):
                    use_med_potion()
                elif hit_control(p, QUICK_REPAIR, 30.0):
                    use_repair()
                elif hit_control(p, QUICK_PARRY, 30.0):
                    block_touch_index = event.index
                    block_held = true
                    attack_held = false
                    attack_charge = 0.0
                    charged_next = false
                    attack_time = 0.0
                    attack_hit_pending = false
                    attack_queued = false
                    use_parry()
                elif p.y < 85.0 and p.x > 910.0:
                    set_game_paused(true)
                    save_game()
                elif p.y < 85.0 and p.x >= 788.0 and p.x <= 910.0:
                    map_visible = not map_visible
                elif p.y < 85.0 and p.x > 675.0 and p.x < 730.0:
                    inventory_visible = true
                elif p.y < 85.0 and p.x > 730.0:
                    map_visible = true
            elif mode == "cutscene":
                if Rect2(800, 0, 160, 48).has_point(p): skip_boss_cutscene()
                elif cutscene_elapsed > 0.22: request_story_advance()
            elif mode == "prologue":
                if cutscene_elapsed > 0.22: request_story_advance()
            elif mode == "settings":
                for i in range(12):
                    if settings_rect(i).has_point(p):
                        settings_selection = i
                        settings_action(i)
                        break
            elif mode == "ending" or mode == "credits":
                if mode == "credits" or ending_time >= 12.0:
                    mode = "menu"
                else:
                    ending_time = minf(12.0, (floorf(ending_time / 4.0) + 1.0) * 4.0)
        else:
            if event.index == joystick_touch_index:
                joystick_touch_index = -1
                joystick_axis = 0.0
                joystick_knob = Vector2.ZERO
            if event.index == block_touch_index:
                block_touch_index = -1
                block_held = false
            if event.index == pulse_touch_index:
                release_pulse_hold()
            if event.index == attack_touch_index:
                release_held_attack()
                attack_touch_index = -1
            touches.erase(event.index)
            jump_held = false
        update_touch()
    elif event is InputEventScreenDrag:
        touches[event.index] = event.position
        update_touch()
    elif event is InputEventKey and not event.pressed and event.keycode == KEY_Q:
        if pulse_touch_index == -2: release_pulse_hold()
    elif event is InputEventKey and not event.pressed and event.keycode == KEY_L:
        block_held = false
    elif event is InputEventKey and not event.pressed and event.keycode == KEY_J:
        release_held_attack()
    elif event is InputEventKey and event.pressed and not event.echo:
        if mode == "menu":
            if event.keycode == KEY_UP: menu_selection = (menu_selection + menu_buttons.size() - 1) % menu_buttons.size()
            elif event.keycode == KEY_DOWN: menu_selection = (menu_selection + 1) % menu_buttons.size()
            elif event.keycode == KEY_ENTER:
                menu_pending = menu_selection
                menu_flash = 0.16
        elif mode == "story_menu":
            if event.keycode == KEY_UP: story_selection = posmod(story_selection - 1, story_buttons.size())
            elif event.keycode == KEY_DOWN: story_selection = (story_selection + 1) % story_buttons.size()
            elif event.keycode == KEY_ENTER or event.keycode == KEY_SPACE: choose_story(story_selection)
            elif event.keycode == KEY_ESCAPE: choose_story(3)
        elif mode == "opening_demo":
            if event.keycode == KEY_ESCAPE: cinematics.finish(true)
            elif event.keycode == KEY_SPACE or event.keycode == KEY_P: cinematics.toggle_pause()
        elif mode == "cutscene":
            if event.keycode == KEY_ESCAPE: skip_boss_cutscene()
            elif event.keycode == KEY_ENTER or event.keycode == KEY_SPACE: request_story_advance()
        elif mode == "prologue" and (event.keycode == KEY_ENTER or event.keycode == KEY_SPACE):
            request_story_advance()
        elif mode == "ending" and event.keycode == KEY_ENTER:
            if ending_time >= 12.0: mode = "menu"
        elif mode == "settings":
            if event.keycode == KEY_UP: settings_selection = posmod(settings_selection - 1, 12)
            elif event.keycode == KEY_DOWN: settings_selection = (settings_selection + 1) % 12
            elif event.keycode == KEY_LEFT: settings_action(settings_selection, -1)
            elif event.keycode == KEY_RIGHT or event.keycode == KEY_ENTER: settings_action(settings_selection, 1)
            elif event.keycode == KEY_ESCAPE: settings_back()
        elif mode == "play":
            if paused:
                if event.keycode == KEY_UP: pause_selection = posmod(pause_selection - 1, PAUSE_BUTTONS.size())
                elif event.keycode == KEY_DOWN: pause_selection = (pause_selection + 1) % PAUSE_BUTTONS.size()
                elif event.keycode == KEY_ENTER or event.keycode == KEY_SPACE: pause_action(pause_selection)
                elif event.keycode == KEY_ESCAPE: set_game_paused(false)
                elif event.keycode == KEY_M: pause_action(2)
                return
            if event.keycode == KEY_SPACE or event.keycode == KEY_W:
                beast_bosses.jump_pressed()
                jump = true
            if event.keycode == KEY_J:
                attack_held = true
                attack_charge = 0.0
            if event.keycode == KEY_L:
                block_held = true
                attack_held = false
                attack_charge = 0.0
                charged_next = false
                attack_time = 0.0
                attack_hit_pending = false
                attack_queued = false
                use_parry()
            if event.keycode == KEY_G: travel_branch()
            if event.keycode == KEY_Q: begin_pulse_hold(-2)
            if event.keycode == KEY_K: use_dash()
            if event.keycode == KEY_E:
                if not interact_story(): use_vision()
            if event.keycode == KEY_R: use_repair()
            if event.keycode == KEY_1: use_med_potion()
            if event.keycode == KEY_I: inventory_visible = not inventory_visible
            if event.keycode == KEY_X: cycle_weapon()
            if event.keycode == KEY_TAB:
                map_visible = not map_visible
                inventory_visible = false
            if event.keycode == KEY_ESCAPE:
                save_game()
                set_game_paused(true)

func update_touch() -> void:
    left = false
    right = false
    jump_held = false
    joystick_axis = 0.0
    joystick_knob = Vector2.ZERO
    if mode != "play" or paused or map_visible or inventory_visible:
        return
    if joystick_touch_index >= 0 and touches.has(joystick_touch_index):
        var point: Vector2 = touches[joystick_touch_index] * Vector2(W, H) / get_viewport_rect().size
        var offset := point - PAD_CENTER
        joystick_knob = offset.limit_length(60.0 * control_scale)
        var raw := clampf(joystick_knob.x / (60.0 * control_scale), -1.0, 1.0)
        joystick_axis = 0.0 if absf(raw) < 0.18 else signf(raw) * (absf(raw) - 0.18) / 0.82
        left = joystick_axis < 0.0
        right = joystick_axis > 0.0
    for v in touches.values():
        var point: Vector2 = v * Vector2(W, H) / get_viewport_rect().size
        if hit_control(point, ACTION_JUMP, 47.0): jump_held = true

func boss_identity() -> int:
    return maxi(0, BOSS_ROOMS.find(room))

func boss_patterns() -> Array[String]:
    match boss_identity():
        0: return ["dog_dash", "dog_missiles", "furnace_howl", "dog_burst"]
        1: return ["crane_hook", "spider_leap", "spider_venom", "spider_swarm"]
        2: return ["press_crush", "crab_wave", "crab_water", "crab_guard"]
        3: return ["tesla_arc", "jelly_laser", "jelly_storm", "jelly_pulse"]
        _: return ["mantis_slash", "horn_charge", "mantis_blades", "mantis_shadow"]

func scaled_boss_damage(amount: int) -> int:
    return amount

func update_guardian(delta: float) -> void:
    beast_bosses.update(self, delta)

func boss_fire_spread(count: int, vertical_step: float = 17.0) -> void:
    var direction: float = -1.0 if hero.x < enemy_x else 1.0
    for i in range(count):
        enemy_projectiles.append(Vector2(enemy_x + direction * 49.0, FLOOR - 48.0 - float(i) * vertical_step))
        projectile_directions.append(direction)
        shot_types.append(-1)

func execute_guardian_attack() -> void:
    boss_attack_kind = boss_action
    boss_attack_fx = 0.52 + float(boss_phase) * 0.12
    play_sfx(sfx_zap)
    match boss_action:
        "furnace_howl":
            boss_fire_spread(3 + boss_phase, 20.0)
            boss_shockwaves.append(Vector2(enemy_x, -190.0))
            boss_shockwaves.append(Vector2(enemy_x, 190.0))
        "crane_hook":
            if absf(hero.x - boss_target_x) < 55.0:
                vel.x = signf(enemy_x - hero.x) * 300.0
                apply_damage(enemy_x)
        "press_crush":
            if absf(hero.x - enemy_x) < 145.0 and hero.y > FLOOR - 125.0:
                apply_damage(enemy_x)
            boss_shockwaves.append(Vector2(enemy_x, -320.0))
            boss_shockwaves.append(Vector2(enemy_x, 320.0))
        "tesla_arc":
            boss_fire_spread(3 + boss_phase, 32.0)
            boss_traps.append(Vector2(boss_target_x, 1.7))
        "horn_charge":
            boss_charge_dir = signf(hero.x - enemy_x)
            boss_charge_time = 0.55
            boss_shockwaves.append(Vector2(enemy_x, -220.0))
            boss_shockwaves.append(Vector2(enemy_x, 220.0))
        "spider_web":
            boss_traps.append(Vector2(boss_target_x, 3.3))
            boss_traps.append(Vector2(clampf(boss_target_x + 92.0, 50.0, 910.0), 2.7))
        "spider_leap":
            enemy_x = clampf(boss_target_x + (90.0 if enemy_x < hero.x else -90.0), 320.0, 865.0)
            boss_shockwaves.append(Vector2(enemy_x, -260.0))
            boss_shockwaves.append(Vector2(enemy_x, 260.0))
        "spider_venom": boss_fire_spread(3 + boss_phase, 24.0)
        "spider_swarm":
            for i in range(4 + boss_phase):
                boss_mines.append(Vector2(135.0 + float(i) * 137.0, 1.5))
        "dog_dash":
            boss_charge_dir = signf(hero.x - enemy_x)
            boss_charge_time = 0.65
        "dog_missiles": boss_fire_spread(5 + boss_phase, 21.0)
        "dog_mines":
            for i in range(4 + boss_phase):
                boss_mines.append(Vector2(150.0 + float(i) * 145.0, 1.0 + float(i % 2) * 0.35))
        "dog_burst":
            boss_shockwaves.append(Vector2(enemy_x, -430.0))
            boss_shockwaves.append(Vector2(enemy_x, 430.0))
        "jelly_orbs": boss_fire_spread(6 + boss_phase, 26.0)
        "jelly_laser":
            if absf(hero.x - boss_target_x) < 55.0:
                apply_damage(boss_target_x)
        "jelly_storm":
            for i in range(5):
                boss_mines.append(Vector2(110.0 + float(i) * 178.0, 0.9 + float(i % 2) * 0.35))
        "jelly_pulse":
            if absf(hero.x - enemy_x) < 225.0:
                apply_damage(enemy_x)
        "crab_claw":
            if absf(hero.x - enemy_x) < 185.0 and hero.y > FLOOR - 120.0:
                apply_damage(enemy_x)
        "crab_wave":
            for side in [-1.0, 1.0]:
                boss_shockwaves.append(Vector2(enemy_x, side * (300.0 + boss_phase * 75.0)))
                boss_shockwaves.append(Vector2(enemy_x + side * 70.0, side * 200.0))
        "crab_water": boss_fire_spread(4 + boss_phase, 11.0)
        "crab_guard":
            boss_stun = 0.45
            boss_shockwaves.append(Vector2(enemy_x, -190.0))
            boss_shockwaves.append(Vector2(enemy_x, 190.0))
        "mantis_slash":
            if absf(hero.x - enemy_x) < 210.0 and hero.y > FLOOR - 150.0:
                apply_damage(enemy_x)
        "mantis_lunge":
            boss_charge_dir = signf(hero.x - enemy_x)
            boss_charge_time = 0.48
        "mantis_blades": boss_fire_spread(7 + boss_phase, 15.0)
        "mantis_shadow":
            enemy_x = clampf(boss_target_x + (75.0 if enemy_x < hero.x else -75.0), 280.0, 880.0)
            if absf(hero.x - enemy_x) < 105.0:
                apply_damage(enemy_x)
    boss_action = "idle"

func hero_is_grounded() -> bool:
    if hero.y >= FLOOR - 1.5: return true
    for ledge in platforms:
        if absf(hero.y - ledge.position.y) < 2.0 and hero.x >= ledge.position.x - 8.0 and hero.x <= ledge.end.x + 8.0:
            return true
    return false

func damage_enemy(amount: int) -> void:
    if not enemy_alive: return
    if boss_active and not beast_bosses.can_damage(boss_identity()): return
    if not boss_active and not factory_specials.can_damage(primary_special): return
    play_sfx(sfx_robot_impact)
    enemy_hp -= amount
    enemy_stagger = 0.16 if not boss_active else 0.07
    enemy_dodge_timer = 0.0
    if not boss_active:
        enemy_attack_timer = 0.0
        projectile_pending = false
        enemy_burst_left = 0
        enemy_strike_pending = false
        enemy_recovery = 0.28
    enemy_last_hit = elapsed
    damage_numbers.append({"x": enemy_x, "y": FLOOR - 120.0, "t": 0.75, "text": "-%d" % amount})
    for i in range(5):
        debris_particles.append({"p": Vector2(enemy_x, FLOOR - 55.0), "v": Vector2(rng.randf_range(-95, 95), rng.randf_range(-145, -40)), "t": rng.randf_range(0.25, 0.65)})
    hit_fx = 0.25
    enemy_flash = 0.2
    if boss_active: boss_flash = 0.23
    if enemy_hp <= 0:
        if not boss_active: factory_specials.remove_robot(primary_special)
        enemy_hp = 0
        enemy_alive = false
        kills += 1
        while best_room_times.size() <= room: best_room_times.append(0.0)
        if best_room_times[room] <= 0.0 or room_time < best_room_times[room]: best_room_times[room] = room_time
        enemy_projectiles.clear()
        projectile_directions.clear()
        shot_types.clear()
        boss_shockwaves.clear()
        boss_mines.clear()
        boss_traps.clear()
        defeat_fx = 0.55
        defeat_x = enemy_x
        enemy_death_time = 0.55
        death_x = enemy_x
        death_kind = boss_identity() if boss_active else enemy_type
        death_direction = -1.0 if hero.x < enemy_x else 1.0
        death_is_boss = boss_active
        scrap += 8 if boss_active else 1
        if not defeated_rooms.has(room): defeated_rooms.append(room)
        if boss_active:
            var reward_idx := BOSS_ROOMS.find(room)
            if reward_idx >= 0 and not earned_boss_rewards.has(reward_idx):
                pending_boss = reward_idx
                recovery_stage = 1
                recovery_x = enemy_x
                med_potions += 2
                notice_text = "БОСС ПОВЕРЖЕН. ОБЫЩИ ЕГО"
                notice_time = 4.0
        elif room % 7 == 0: med_potions += 1
        save_game()

func hit_turret(index: int, damage: int) -> void:
    if index < 0 or index >= turrets.size(): return
    play_sfx(sfx_robot_impact)
    var turret: Dictionary = turrets[index]
    turret["hp"] = int(turret["hp"]) - damage
    turret["flash"] = 0.22
    damage_numbers.append({"x": float(turret["x"]), "y": FLOOR - 115.0, "t": 0.65, "text": "-%d" % damage})
    if int(turret["hp"]) <= 0:
        scrap += 1
        defeat_fx = 0.55
        defeat_x = float(turret["x"])
        turrets.remove_at(index)
        save_game()
    else:
        turrets[index] = turret

func damage_dash_targets(from_x: float, to_x: float) -> void:
    if hero.y <= FLOOR - 130.0: return
    var lo := minf(from_x, to_x) - 35.0
    var hi := maxf(from_x, to_x) + 35.0
    if enemy_alive and not dash_hit_ids.has("primary") and enemy_x >= lo and enemy_x <= hi:
        if boss_active or factory_specials.can_damage(primary_special):
            dash_hit_ids["primary"] = true
            damage_enemy(20)
    for i in range(turrets.size() - 1, -1, -1):
        var key := "turret_" + str(turrets[i].get("x", i))
        var x := float(turrets[i]["x"])
        if not dash_hit_ids.has(key) and x >= lo and x <= hi:
            dash_hit_ids[key] = true
            hit_turret(i, 20)

func use_dash() -> void:
    if not has_implant("legs", 3) or dash_cooldown > 0.0 or paused or factory_specials.player_restrained(): return
    dash_time = 0.18
    dash_hit_ids.clear()
    for i in range(5):
        footstep_fx.append({"p": Vector2(hero.x - facing * i * 7, hero.y), "t": 0.18 + i * 0.04})
    dash_cooldown = 1.05 - 0.15 * implant_level("legs")
    invulnerable = maxf(invulnerable, 0.2)

func use_repair() -> void:
    if paused or repair_kits <= 0 or health >= max_health(): return
    play_sfx(sfx_repair)
    repair_kits -= 1
    health = mini(max_health(), health + 40)
    pulse_fx = 0.45
    notice_text = "РЕМОНТ: +40 HP"
    notice_time = 1.6
    save_game()

func use_mine() -> void:
    if paused or upgrades < 3 or mine_cooldown > 0.0: return
    play_sfx(sfx_shield)
    mine_cooldown = 5.8
    player_mines.append({"x": clampf(hero.x + facing * 75.0, 75.0, 890.0), "timer": 1.05})

func update_level_systems(delta: float) -> void:
    var active_revision := room_revision
    for i in range(loot_items.size() - 1, -1, -1):
        var item: Dictionary = loot_items[i]
        if hero.distance_to(Vector2(float(item["x"]), float(item["y"]))) < 67.0:
            hero_motion.interact()
            var identifier: String = str(item["id"])
            looted_ids.append(identifier)
            loot_items.remove_at(i)
            scrap += 1
            pickup_streak += 1
            pickup_streak_timer = 5.0
            var streak_heal := pickup_streak >= 3 and health < max_health()
            if pickup_streak >= 3:
                pickup_streak = 0
                health = mini(max_health(), health + 10)
            play_sfx(sfx_pickup)
            if scrap % 5 == 0:
                repair_kits = mini(5, repair_kits + 1)
                notice_text = "5 ДЕТАЛЕЙ: +1 РЕМОНТ"
            elif streak_heal:
                notice_text = "СЕРИЯ ДЕТАЛЕЙ: +10 HP"
            else:
                notice_text = "НАЙДЕНА ДЕТАЛЬ"
            notice_time = 1.25
            save_game()
    for hazard in hazards:
        var phase := fposmod(elapsed + float(hazard["phase"]), 3.6)
        if phase > 0.7 and phase < 1.75 and absf(hero.x - float(hazard["x"])) < 24.0 and hero.y > FLOOR - 40.0:
            apply_damage(float(hazard["x"]))
            if room_revision != active_revision: return
    for i in range(turrets.size() - 1, -1, -1):
        var turret: Dictionary = turrets[i]
        turret["timer"] = float(turret["timer"]) - delta
        turret["flash"] = maxf(0.0, float(turret["flash"]) - delta)
        if float(turret["timer"]) <= 0.0 and absf(hero.x - float(turret["x"])) < 540.0:
            turret["timer"] = 2.4 + float(i) * 0.4
            var direction := 1.0 if hero.x > float(turret["x"]) else -1.0
            enemy_projectiles.append(Vector2(float(turret["x"]) + direction * 45.0, FLOOR - 66.0))
            projectile_directions.append(direction)
            shot_types.append(-1)
        turrets[i] = turret
    for i in range(player_mines.size() - 1, -1, -1):
        var placed: Dictionary = player_mines[i]
        placed["timer"] = float(placed["timer"]) - delta
        var mx := float(placed["x"])
        if float(placed["timer"]) <= 0.0 or (enemy_alive and absf(enemy_x - mx) < 42.0):
            play_sfx(sfx_zap)
            mine_fx.append(Vector2(mx, 0.45))
            if enemy_alive and absf(enemy_x - mx) < 120.0:
                damage_enemy(3)
                if boss_active: boss_stun = 0.4
            for t in range(turrets.size() - 1, -1, -1):
                if absf(float(turrets[t]["x"]) - mx) < 125.0: hit_turret(t, 3)
            player_mines.remove_at(i)
        else:
            player_mines[i] = placed

func draw_additional_enemies() -> void:
    pass

func draw_world_features() -> void:
    # Draw the three yard supports before the beacon, actors and other objects.
    if room == 0 and not is_endless_mode():
        for support_index in range(platforms.size()):
            YardFloor105.draw_support(self, platforms[support_index], FLOOR, support_index)
    # Checkpoint beacon, activated by reaching the middle of the sector.
    draw_rect(Rect2(458,FLOOR-38,22,38),Color("29282a"))
    draw_rect(Rect2(460,FLOOR-35,17,34),Color("65584b"))
    for slat in 4: draw_rect(Rect2(463,FLOOR-20+slat*4,11,2),Color("302e2e"))
    draw_circle(Vector2(469, FLOOR - 31), 5.0, Color("64e6be") if checkpoint_active else Color("6a7a86"))
    if checkpoint_active: draw_arc(Vector2(469, FLOOR - 39), 19.0 + sin(elapsed * 4.0) * 3.0, 0, TAU, 24, Color("64e6be", 0.5), 2)
    for ledge in platforms:
        if room == 0 and not is_endless_mode():
            YardFloor105.draw_ledge(self, ledge, FLOOR)
        else:
            var platform_colors := [Color("b39a71"), Color("da9a63"), Color("76b3a6"), Color("98bdd2"), Color("c9a47d")]
            var platform_ink: Color = platform_colors[sector_index()]
            draw_rect(Rect2(ledge.position.x, ledge.position.y - 1.0, ledge.size.x, 13), Color("17212b"))
            draw_rect(Rect2(ledge.position.x, ledge.position.y, ledge.size.x, 4), platform_ink)
            draw_line(ledge.position + Vector2(0, 12), ledge.position + Vector2(ledge.size.x, 12), Color(platform_ink, 0.34), 1.0)
            for k in range(5):
                draw_circle(Vector2(ledge.position.x + 14 + k * (ledge.size.x - 27) / 4.0, ledge.position.y + 8), 1.8, Color("91a5aa"))
            for support in [17.0, ledge.size.x - 17.0]:
                draw_line(ledge.position + Vector2(support, 13), Vector2(ledge.position.x + support + 12, FLOOR), Color("26303b"), 4.0)
    for item in loot_items:
        var pos := Vector2(float(item["x"]), float(item["y"]) + sin(elapsed * 3.0 + float(item["x"])) * 5.0)
        draw_circle(pos, 18, Color(1.0, 0.65, 0.2, 0.12))
        draw_arc(pos, 9, 0, TAU, 14, Color("f8c67b"), 3)
        for k in range(6):
            var dir := Vector2(cos(float(k) * TAU / 6.0), sin(float(k) * TAU / 6.0))
            draw_line(pos + dir * 8, pos + dir * 13, Color("f8c67b"), 2)
        draw_circle(pos, 3, Color("d2f4ff"))
    for hazard in hazards:
        var hx := float(hazard["x"])
        var phase := fposmod(elapsed + float(hazard["phase"]), 3.6)
        var active := phase > 0.7 and phase < 1.75
        if int(hazard["kind"]) != 1:
            PowerLineHazard.draw(self, hx, FLOOR, phase, elapsed)
        else:
            # The heated vent retains its own distinct warning and attack.
            draw_rect(Rect2(hx - 26, FLOOR - 6, 52, 11), Color("333d47"))
            for k in range(3): draw_line(Vector2(hx - 15 + k * 15, FLOOR - 5), Vector2(hx - 15 + k * 15, FLOOR + 5), Color("818b95"), 3)
            if active:
                for k in range(4):
                    var dx := sin(elapsed * 18 + k * 2.2) * (7 + k * 4)
                    draw_line(Vector2(hx + dx, FLOOR - 6), Vector2(hx + dx * 1.5, FLOOR - 18 - (k % 2) * 16), Color("ffab6a"), 3)
            else:
                draw_circle(Vector2(hx, FLOOR - 4), 5, Color("ffb977") if phase > 0.45 and phase < 0.70 else Color("596b77"))
    for turret in turrets:
        turret_visual.draw(self, turret, hero.x, FLOOR, elapsed, world_draw_transform)
    for mine in player_mines:
        var mx := float(mine["x"])
        draw_texture_rect(mine_art, Rect2(mx - 31, FLOOR - 34, 62, 40), false)
        draw_arc(Vector2(mx, FLOOR - 13), 20 + sin(elapsed * 13) * 2, 0, TAU, 18, Color("78d7ff", 0.55), 2)
    for fx in mine_fx:
        var radius := (0.45 - fx.y) * 260.0
        draw_arc(Vector2(fx.x, FLOOR - 37), radius, 0, TAU, 48, Color("9de9ff", fx.y * 1.6), 6)

func octagon_points(center: Vector2, radius: float, rotation: float = 0.0) -> PackedVector2Array:
    var points := PackedVector2Array()
    for i in range(8):
        var angle := rotation + PI * 0.125 + float(i) * TAU / 8.0
        points.append(center + Vector2(cos(angle), sin(angle)) * radius)
    return points

func draw_octagon(center: Vector2, radius: float, angle: float, col: Color, width: float = 3.0) -> void:
    var poly := octagon_points(center, radius, angle)
    poly.append(poly[0])
    draw_polyline(poly, col, width, true)

func draw_guardian() -> void:
    boss_arena.draw(self)
    var boss_idx: int = boss_identity()
    var kind: int = boss_idx
    var boss_frame: int = beast_bosses.animation_frame(kind, boss_attack_fx)
    var boss_center := Vector2(enemy_x, FLOOR - 105.0)
    var direction := -1.0 if hero.x < enemy_x else 1.0
    CombatVisuals.enemy(self, boss_combat_atlas, kind, boss_frame, Vector2(enemy_x, FLOOR - beast_bosses.altitude), elapsed, direction, true, enemy_flash, 1.0 if boss_telegraph > 0 else 0.0, clampf(boss_attack_fx / 0.75, 0, 1), 0.0, world_draw_transform)
    var glow: Color = [Color("fa5a52"), Color("edaa65"), Color("bd8cff"), Color("6ed5ff"), Color("a6ff72")][boss_idx]
    if boss_telegraph > 0.0:
        var blink: float = 0.35 + 0.3 * absf(sin(elapsed * 16.0))
        var warning := Color(glow.r, glow.g, glow.b, blink)
        if boss_action in ["spider_leap", "jelly_laser", "mantis_shadow"]:
            draw_rect(Rect2(boss_target_x - 50.0, FLOOR - 200.0, 100.0, 197.0), warning)
        elif boss_action in ["dog_dash", "mantis_lunge", "crab_claw", "mantis_slash"]:
            draw_rect(Rect2(minf(enemy_x, hero.x), FLOOR - 104.0, maxf(12.0, absf(hero.x - enemy_x)), 100.0), warning)
        elif boss_action in ["spider_web", "dog_mines", "jelly_storm", "spider_swarm"]:
            for i in range(5):
                draw_arc(Vector2(140.0 + float(i) * 160.0, FLOOR - 4.0), 40.0, PI, TAU, 20, warning, 4.0)
        else:
            draw_arc(boss_center, 107.0, 0.0, TAU, 40, warning, 5.0)
        for i in range(4):
            var a: float = elapsed * 3.0 + float(i) * TAU / 4.0
            draw_circle(boss_center + Vector2(cos(a), sin(a)) * (72.0 + 8.0 * sin(elapsed * 9.0)), 5.0, glow)
    if boss_attack_fx > 0.0:
        var progress: float = 1.0 - boss_attack_fx / 0.75
        var radius: float = 40.0 + 140.0 * clampf(progress, 0.0, 1.0)
        draw_arc(boss_center, radius, -PI * 0.7, PI * 0.5, 35, Color(glow.r, glow.g, glow.b, boss_attack_fx), 7.0)
        for i in range(9):
            var a: float = float(i) * TAU / 9.0 + elapsed * 7.0
            draw_circle(boss_center + Vector2(cos(a), sin(a)) * radius, 3.0 + boss_attack_fx * 5.0, glow)
        if boss_attack_kind in ["jelly_laser", "spider_venom", "mantis_blades"]:
            draw_line(boss_center, Vector2(boss_target_x, FLOOR - 30.0), Color(glow.r, glow.g, glow.b, boss_attack_fx * 0.85), 5.0)
        elif boss_attack_kind in ["crab_claw", "mantis_slash"]:
            draw_arc(boss_center, 125.0, -PI * 0.85, PI * 0.4, 28, glow, 9.0)
    for wave in boss_shockwaves:
        draw_arc(Vector2(wave.x, FLOOR - 7.0), 27.0, PI, TAU, 20, glow, 5.0)
    for mine in boss_mines:
        draw_texture_rect(mine_art, Rect2(mine.x - 36, FLOOR - 38, 72, 44), false)
        draw_arc(Vector2(mine.x, FLOOR - 3.0), 43.0, PI, TAU, 20, Color("ff9b61"), 3.0)
    for trap in boss_traps:
        draw_arc(Vector2(trap.x, FLOOR - 3.0), 39.0, PI, TAU, 20, Color("e9e9ef", clampf(trap.y / 3.0, 0.2, 1.0)), 4.0)
    if boss_charge_time > 0.0:
        for i in range(7):
            draw_circle(Vector2(enemy_x - boss_charge_dir * (28.0 + float(i) * 16.0), FLOOR - 65.0), 8.0 - float(i) * 0.8, Color(glow.r, glow.g, glow.b, 0.6))
    if boss_flash > 0.0:
        draw_arc(boss_center, 100.0, 0.0, TAU, 40, Color("ffffff", boss_flash * 3.0), 6.0)

func draw_ellipse_custom(center: Vector2, radii: Vector2, color: Color) -> void:
    var pts := PackedVector2Array()
    for i in range(21):
        var a := TAU * float(i) / 20.0
        pts.append(center + Vector2(cos(a) * radii.x, sin(a) * radii.y))
    draw_colored_polygon(pts, color)

func injury_index() -> int:
    if is_endless_mode() or recovery_stage == 0 or pending_boss < 0 or pending_boss > 2: return -1
    return pending_boss

func draw_injured_hero(world: Transform2D) -> void:
    var kind := injury_index()
    if kind < 0: return
    var frame := 0 if absf(vel.x) < 12.0 else 1 + posmod(int(elapsed * 5.0), 3)
    var rect: Array = INJURED_RECTS[kind][frame]
    var scale_factor := 103.5 / 372.0
    var width := float(rect[2]) * scale_factor
    var height := float(rect[3]) * scale_factor
    draw_set_transform_matrix(world * Transform2D(0.0, Vector2(float(facing), 1.0), 0.0, hero))
    draw_texture_rect_region(injured_poses, Rect2(-width * 0.5, -height, width, height), Rect2(rect[0], rect[1], rect[2], rect[3]))
    draw_set_transform_matrix(world)

# Medical chair replaces the original workstation visual.  The existing story
# interaction remains intact until authored seating frames are available.
func draw_story_station() -> void:
    var x := STATION_X
    draw_texture_rect(experimental_chair, Rect2(x - 97, FLOOR - 175, 194, 175), false)


func txt(s: String, p: Vector2, size: int = 21, color: Color = Color.WHITE) -> void:
    draw_string(Localizer.font(UI_FONT), p, Localizer.translate(s), HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

# Split the torso and legs at the waist so their six combinations form a
# complete gait while retaining the selected weapon and installed implants.
func draw_walk_layer(atlas: Texture2D, cell: Vector2, visual_y: float, upper_pose: int, lower_pose: int, hip_offset: float, part: Rect2, cyborg: bool, breath: float = 0.0, opacity: float = 1.0) -> void:
    var bands := [Rect2(0, 0, 1, 0.62), Rect2(0, 0.62, 1, 0.38)]
    for band_index in range(2):
        var region: Rect2 = part.intersection(bands[band_index])
        if region.size.x <= 0.0 or region.size.y <= 0.0: continue
        var frame := upper_pose if band_index == 0 else lower_pose
        var shift := hip_offset if band_index == 1 else 0.0
        var dst := Rect2(-51 + 102 * region.position.x + shift, visual_y + 138 * region.position.y, 102 * region.size.x, 138 * region.size.y)
        if band_index == 0:
            # Stretch from the waist so breathing cannot open a gap at the belt.
            dst.position.y += breath * (1.0 - region.position.y / .62)
            dst.size.y -= breath * region.size.y / .62
        var src := Rect2((frame + region.position.x) * cell.x, (float(int(cyborg)) + region.position.y) * cell.y, region.size.x * cell.x, region.size.y * cell.y)
        draw_texture_rect_region(atlas, dst, src, Color(1.0, 1.0, 1.0, opacity))

func _draw() -> void:
    if mode == "controls":
        draw_rect(Rect2(0, 0, W, H), Color("10212a"))
        txt("ПЕРЕТАЩИ КНОПКИ ПАЛЬЦЕМ", Vector2(35, 105), 21, Color("efd1aa"))
        draw_rect(Rect2(300, 25, 200, 48), Color("34505a"))
        draw_rect(Rect2(520, 25, 205, 48), Color("34505a"))
        draw_rect(Rect2(750, 25, 175, 48), Color("496760"))
        txt("МЕНЬШЕ", Vector2(325, 55), 17)
        txt("РАЗМЕР: %d%%" % int(control_scale * 100), Vector2(535, 55), 16)
        txt("ГОТОВО", Vector2(785, 55), 18)
        var captions := ["ХОД", "ЗЕЛЬЕ", "РЕМОНТ", "БЛОК", "ИМПУЛЬС", "РЫВОК", "ЗРЕНИЕ", "ПРЫЖОК", "УДАР"]
        for i in range(CONTROL_NAMES.size()): button(get(CONTROL_NAMES[i]), CONTROL_RADII[i], captions[i])
        return
    if mode == "loading":
        draw_texture_rect(menu_art, Rect2(0, 0, W, H), false)
        draw_rect(Rect2(0, 0, W, H), Color(0.008, 0.018, 0.027, 0.82))
        draw_line(Vector2(67, 390), Vector2(470, 390), Color("4f6c70"), 2)
        var pulse_x := 67.0 + fposmod(loading_time * 180.0, 380.0)
        draw_line(Vector2(pulse_x, 390), Vector2(pulse_x + 22, 390), Color("e7b37a"), 3)
        txt("МЁРТВЫЙ ЦЕХ", Vector2(65, 195), 42, Color("edf0e7"))
        txt("ПРОБУЖДЕНИЕ МАШИН", Vector2(68, 231), 16, Color("d59c70"))
        txt("Подготовка к путешествию", Vector2(68, 374), 18, Color("c0d1cc"))
        txt("Слушай завод. Найди свой путь.", Vector2(68, 424), 15, Color("94aaa9"))
        return
    if mode == "menu":
        draw_texture_rect(menu_art, Rect2(0, 0, W, H), false)
        var night_phase := fposmod(elapsed, 7.0)
        var night := smoothstep(5.0, 5.4, night_phase) * (1.0 - smoothstep(6.5, 7.0, night_phase))
        if night > 0.0:
            draw_rect(Rect2(0, 0, W, H), Color(0.005, 0.015, 0.04, night * 0.65))
        draw_rect(Rect2(0, 0, 410, H), Color(0.012, 0.023, 0.027, 0.76))
        draw_line(Vector2(50, 61), Vector2(50, 153), Color("d3a471"), 3)
        txt("МЁРТВЫЙ", Vector2(69, 100), 45, Color("f1e7d6"))
        txt("ЦЕХ", Vector2(69, 150), 45, Color("e1a776"))
        txt("ТАМ, ГДЕ МАШИНЫ ПОМНЯТ", Vector2(70, 176), 13, Color("b4c5bf"))
        var labels := ["СЮЖЕТ", "БЕСКОНЕЧНЫЙ", "МАГАЗИН", "НАСТРОЙКИ", "ВЫХОД"]
        for i in range(menu_buttons.size()):
            var rect: Rect2 = menu_buttons[i]
            var active := i == menu_selection
            draw_rect(rect, Color(0.13, 0.21, 0.22, 0.94) if active else Color(0.025, 0.06, 0.07, 0.83))
            draw_rect(rect.grow(2), Color("d3a471", 0.30) if active else Color("506961", 0.20), false, 1.0)
            draw_rect(rect, Color("d3a471") if active else Color("506961"), false, 1.0)
            draw_line(rect.position + Vector2(13, 7), rect.position + Vector2(rect.size.x - 13, 7), Color("d9bc93", 0.30), 1.0)
            if active: draw_rect(Rect2(rect.position, Vector2(4, rect.size.y)), Color("d3a471"))
            txt(labels[i], rect.position + Vector2(19, 27), 19, Color("fff3db") if active else Color("b8c7bf"))
            txt("%02d" % (i + 1), rect.position + Vector2(238, 27), 14, Color("c99d75") if active else Color("668079"))
        txt("ВЕРСИЯ 9.1 • ТЕСТ", Vector2(70, 520), 12, Color("809893"))
        return
    if mode == "story_menu":
        draw_texture_rect(menu_art, Rect2(0, 0, W, H), false)
        draw_rect(Rect2(0, 0, W, H), Color(0.008, 0.018, 0.027, 0.78))
        var panel := Rect2(265, 125, 430, 315)
        var box := StyleBoxFlat.new()
        box.bg_color = Color(0.045, 0.09, 0.105, 0.97)
        box.border_color = Color("b38b6a")
        box.set_border_width_all(2)
        box.set_corner_radius_all(12)
        draw_style_box(box, panel)
        txt("СЮЖЕТ", Vector2(300, 170), 30, Color("f1d1a5"))
        var labels := ["НОВАЯ ИГРА", "ПРОДОЛЖИТЬ ИГРУ", "ПОВТОР ВСТУПЛЕНИЯ", "НАЗАД"]
        var has_save := has_story_save()
        for i in range(story_buttons.size()):
            var active := story_selection == i
            var enabled := i != 1 or has_save
            var button_box := StyleBoxFlat.new()
            button_box.bg_color = Color(0.17, 0.28, 0.29, 0.95) if active and enabled else Color(0.07, 0.13, 0.15, 0.92)
            button_box.border_color = Color("d3a471") if active and enabled else Color("506961")
            button_box.set_border_width_all(1)
            button_box.set_corner_radius_all(8)
            draw_style_box(button_box, story_buttons[i])
            txt(labels[i], story_buttons[i].position + Vector2(20, 33), 19, Color("fff0da") if enabled else Color("657678"))
        if not has_save: txt("НЕТ СОХРАНЕНИЯ", Vector2(555, 287), 11, Color("829391"))
        return
    if mode == "opening_demo":
        draw_rect(Rect2(0, 0, W, H), Color.BLACK)
        return
    if mode == "settings" or mode == "credits":
        draw_rect(Rect2(0, 0, W, H), Color("0d1923"))
        if mode == "settings":
            draw_rect(Rect2(72, 50, 816, 430), Color("152630"))
            draw_rect(Rect2(72, 50, 816, 430), Color("9b8068"), false, 1.0)
            txt("НАСТРОЙКИ", Vector2(94, 91), 27, Color("f0ad71"))
            for i in range(12):
                var rect := settings_rect(i)
                var active := i == settings_selection
                draw_rect(rect, Color("304b4c") if active else Color("1d3239"))
                draw_rect(rect, Color("c7a27a") if active else Color("4c6363"), false, 1.0)
                txt(settings_label(i), rect.position + Vector2(11, 27), 15, Color("f0e3d0") if active else Color("b9c8c2"))
            txt("A / D: ХОД   SPACE: ПРЫЖОК   J: УДАР   L: БЛОК", Vector2(95, 452), 13, Color("91a7a4"))
        else:
            draw_rect(Rect2(190, 85, 590, 370), Color("152c3a"))
            draw_rect(Rect2(190, 85, 590, 370), Color("5c8291"), false, 2.0)
            txt("СОЗДАТЕЛИ", Vector2(232, 145), 34, Color("f0ad71"))
            txt("МЁРТВЫЙ ЦЕХ  /  ИГРОВОЙ ПРОТОТИП", Vector2(232, 210), 21)
        return
    if mode == "cutscene" or mode == "ending" or mode == "prologue":
        draw_story_scene()
        return
    # Layered backdrop with animated dark overlay, parallax silhouettes, moving foreground.
    var world_offset := Vector2(W * 0.5 - camera_x * CAMERA_ZOOM, 60.0 + FLOOR * (1.0 - CAMERA_ZOOM))
    if camera_shake_enabled and screen_shake > 0.0:
        world_offset += Vector2(sin(elapsed * 75.0) * screen_shake * 4.0, cos(elapsed * 62.0) * screen_shake * 3.0)
    world_offset = world_offset.round()
    var world_transform := Transform2D(0.0, Vector2(CAMERA_ZOOM, CAMERA_ZOOM), 0.0, world_offset)
    world_draw_transform = world_transform
    District.draw(self,world_transform)
    if room==branch_anchor(sector_index()) or room==branch_first(sector_index()):
        RoomGateVisual.draw(self, 610, FLOOR, sector_index(), enemy_alive or not turrets.is_empty() or branch_destination(room)<0, elapsed)
    if not has_meta("trailer"):
        # Location label follows the same ten-room grouping as the scenery.
        var zone_accent: Color = Backdrops.ACCENTS[sector_index()]
        draw_rect(Rect2(698, 157, 191, 30), Color(0.02, 0.04, 0.07, 0.72))
        txt("УРОВЕНЬ %02d" % room_display_number(), Vector2(722, 179), 17, zone_accent)
    # Raised steel platforms, timed environmental hazards and collectible modules.
    draw_world_features()
    # Frame each seam in world space; exits stay closed while defenders remain.
    var locked := enemy_alive or not turrets.is_empty() or recovery_stage > 0
    var previous := previous_visual_room(room)
    if previous >= 0:
        RoomGateVisual.draw(self, 54.0, FLOOR, room_sector(previous), locked, elapsed, previous)
    if next_corridor_room(room) >= 0 or room == MAIN_ROOMS - 1:
        RoomGateVisual.draw(self, W-54, FLOOR, District.index(self), locked, elapsed, room)
    if not is_endless_mode() and boss_room():
        draw_story_station()
    if recovery_stage > 0:
        CombatVisuals.enemy(self, boss_combat_atlas, pending_boss, 2, Vector2(recovery_x, FLOOR), elapsed, -1.0, true, 0.0, 0.0, 0.0, 0.0, world_draw_transform)
        draw_rect(Rect2(recovery_x - 48, FLOOR - 12, 96, 12), Color(0.08, 0.09, 0.10, 0.5))
    # Separately rendered enemy sprite, not painted onto the background.
    if enemy_alive and boss_active:
        draw_guardian()
    elif enemy_alive and not factory_specials.is_hidden(primary_special):
        var frame := 0
        if enemy_state in ["chase", "patrol"]: frame = int(elapsed * (7.0 if enemy_state == "chase" else 4.0)) % 2
        if enemy_state == "windup": frame = 2
        if enemy_strike_fx > 0.0 or bool(primary_special.get("attached", false)): frame = 3
        var windup := clampf(1.0 - enemy_attack_timer / enemy_attack_duration, 0, 1) if enemy_state == "windup" else 0.0
        var enemy_altitude := 70.0 if enemy_type in FactoryEnemies.AIR else 0.0
        if enemy_type == 2 and dog_lunge_time > 0.0:
            enemy_altitude = sin((1.0 - dog_lunge_time / 0.26) * PI) * 45.0
        if enemy_type == 13 and float(primary_special.get("lunge", 0.0)) > 0.0:
            enemy_altitude = sin((0.65 - float(primary_special["lunge"])) / 0.65 * PI) * 65.0
        CombatVisuals.enemy(self, enemy_combat_atlas, enemy_type, frame, Vector2(enemy_x, FLOOR - enemy_altitude), elapsed, enemy_direction, false, enemy_flash, windup, enemy_strike_fx / 0.20, 0.0, world_draw_transform)
        if not has_meta("trailer"):
            if enemy_state == "windup":
                txt(arsenal.NAMES[enemy_type], Vector2(enemy_x-52,FLOOR-enemy_altitude-111),14,Color("ffe0a2"))
                var ranged := int(FactoryEnemies.get_data(enemy_type)[6]) > 0
                var warning_reach: float = float(FactoryEnemies.get_data(enemy_type)[3])
                var start_x := enemy_x if enemy_direction > 0 else enemy_x - warning_reach
                draw_rect(Rect2(start_x, FLOOR - 8, warning_reach, 5), Color(1.0, 0.64, 0.3, 0.18 + windup * 0.35))
            if enemy_enraged:
                draw_arc(Vector2(enemy_x, FLOOR - 45), 55, 0, TAU, 32, Color("ff6557", 0.22 + sin(elapsed * 8) * 0.08), 2)
            var enemy_bar_y := FLOOR - (142.0 if enemy_type in FactoryEnemies.AIR else 104.0)
            draw_rect(Rect2(enemy_x - 25, enemy_bar_y, 50, 5), Color("242b32"))
            draw_rect(Rect2(enemy_x - 25, enemy_bar_y, 50.0 * float(enemy_hp) / float(maxi(1, enemy_max_health())), 5), Color("ef7950"))
    draw_additional_enemies()
    if boss_active and enemy_alive:
        beast_bosses.draw(self, FLOOR, elapsed, enemy_combat_atlas, world_draw_transform)
        AnimationFX.boss(self)
    if enemy_alive and not boss_active: factory_specials.draw_robot(self, primary_special, FLOOR, elapsed)
    factory_specials.draw(self, FLOOR, elapsed)
    # Player discs use their own hit checks and never collide with the hero.
    for disc in player_discs:
        var p: Vector2 = disc["pos"]
        arsenal.FX.cel(self,35,elapsed*2,p,Vector2(42,42))
    # Draw all projectiles, including turret fire and boss projectiles.
    for i in range(enemy_projectiles.size()):
        var projectile: Vector2 = enemy_projectiles[i]
        if i < shot_types.size() and shot_types[i] == 7:
            draw_circle(projectile,10,Color("ff5522"))
            draw_circle(projectile,6,Color("ffdb65"))
            draw_line(projectile,projectile-Vector2(projectile_directions[i]*22,5),Color("ff892a"),4)
            continue
        if i < shot_types.size() and shot_types[i] == 8:
            draw_polyline(PackedVector2Array([projectile-Vector2(20,6),projectile+Vector2(-4,5),projectile+Vector2(2,-6),projectile+Vector2(15,4)]),Color("79f6ff"),4)
            continue
        draw_texture_rect(orb_art, Rect2(projectile - Vector2(24, 24), Vector2(48, 48)), false)
        for bolt in range(4):
            var angle := elapsed * 6.0 + float(bolt) * TAU / 4.0 + float(i)
            var ray := Vector2(cos(angle), sin(angle))
            var tangent := Vector2(-ray.y, ray.x)
            var start := projectile + ray * 8
            var mid := projectile + ray * 14 + tangent * (4 if bolt % 2 == 0 else -4)
            var tip := projectile + ray * (20 + 3 * sin(elapsed * 12 + bolt))
            draw_polyline(PackedVector2Array([start, mid, tip]), Color("a6edff", 0.8), 2)
    if enemy_death_time > 0.0:
        CombatVisuals.enemy(self, boss_combat_atlas if death_is_boss else enemy_combat_atlas, death_kind, 0, Vector2(death_x, FLOOR), elapsed, death_direction, death_is_boss, 0.0, 0.0, 0.0, enemy_death_time, world_draw_transform)
    if defeat_fx > 0.0:
        for i in range(12):
            var a := TAU * float(i) / 12.0
            var r := (0.55 - defeat_fx) * 125.0
            draw_circle(Vector2(defeat_x, FLOOR - 29) + Vector2(cos(a), sin(a)) * r, 3.0, Color(0.3, 0.85, 1.0, defeat_fx))
    # Reference-based survivor: human before the first implant, cyborg afterward.
    if pulse_held and mode == "play" and not paused and not map_visible and not inventory_visible:
        var pulse_center := hero + Vector2(0, -48)
        for segment in range(32):
            var angle := TAU * float(segment) / 32.0
            draw_arc(pulse_center, pulse_radius(), angle, angle + TAU / 48.0, 4, Color(0.45, 0.88, 0.94, 0.65), 2.0, true)
    if pulse_fx > 0.0:
        draw_arc(hero + Vector2(0, -48), 18.0 + 32.0 * (1.0 - pulse_fx / 0.45), 0.0, TAU, 32, Color(0.7, 0.9, 0.94, pulse_fx), 2.0)
    District.contact(self,hero,26,1.0,true)
    if injury_index() >= 0:
        draw_injured_hero(world_transform)
    elif invulnerable <= 0.0 or int(elapsed * 14.0) % 2 == 0:
        # Eight deliberate poses with body compression and follow-through.
        var grounded: bool = hero_is_grounded()
        var moving: bool = absf(vel.x) > 12.0
        var bob: float = sin(hero_step * 2.5) * 1.6 if moving and grounded else sin(elapsed * 2.5) * 0.6
        var progress := clampf(1.0 - attack_time / attack_duration, 0.0, 1.0)
        var walking := hero_motion.is_gait() and grounded and attack_time <= 0.0 and not block_held and hero_hurt_time <= 0.0
        var walk_pose: Dictionary = WalkAnimation.stance(hero_step, vel.x, elapsed, dash_time > 0.0) if walking else {}
        if walking: bob = float(walk_pose["bob"])
        var pose: int = 0
        if hero_hurt_time > 0.0:
            pose = 7
        elif block_held:
            pose = block_pose_for_weapon(weapon_index)
        elif attack_time > 0.0:
            if attack_weapon_index == 2:
                var fist_windups := [3, 0, 3, 1, 3]
                var fist_hits := [4, 5, 4, 5, 4]
                pose = int(fist_windups[fist_combo_step]) if progress < 0.30 else int(fist_hits[fist_combo_step]) if progress < 0.70 else 5
            else:
                var attack_phase := mini(5, int(progress * 6.0))
                pose = [3, 3, 4, 4, 5, 5][attack_phase]
        elif not grounded:
            pose = 6
        elif walking:
            pose = int(walk_pose["pose"])
        var fist_strike_frame := not block_held and attack_weapon_index == 2 and attack_time > 0.0 and progress >= 0.30
        var active_poses: Texture2D = weapon_pose_atlas(weapon_index)
        if fist_strike_frame: active_poses = fist_combo_poses
        var columns := 5.0 if fist_strike_frame else 8.0
        var cell := Vector2(float(active_poses.get_width()) / columns, float(active_poses.get_height()) / 2.0)
        var base_x := (fist_combo_step if fist_strike_frame else pose) * cell.x
        var cyborg_x := base_x
        var cyborg_y := cell.y
        var feet := [319.0, 320.0, 320.0, 319.0, 320.0, 320.0, 265.0, 323.0]
        if true:
            match weapon_index:
                0: feet = [319.0, 320.0, 319.0, 319.0, 320.0, 320.0, 262.0, 323.0]
                1: feet = [324.0, 323.0, 323.0, 324.0, 323.0, 323.0, 266.0, 324.0]
                2: feet = [319.0, 319.0, 319.0, 320.0, 320.0, 320.0, 263.0, 322.0]
                4: feet = [319.0, 319.0, 319.0, 319.0, 320.0, 320.0, 261.0, 322.0]
        var foot_baseline := 373.0 if fist_strike_frame else float(feet[pose])
        var visual_y: float = -138.0 + bob + (cell.y - foot_baseline) * 138.0 / cell.y
        var squash := hero_land_time / 0.16 * 0.09
        var lean := visual_lean if attack_time <= 0 else 0.0
        if block_held:
            var guard_lean := {-1: -0.025, 0: 0.035, 1: -0.10, 2: 0.055, 4: -0.045}
            lean = (float(guard_lean.get(weapon_index, 0.0)) + sin(elapsed * 3.0) * 0.012) * float(facing)
        if walking:
            lean = lerpf(visual_lean, float(walk_pose["lean"]), visual_motion)
            squash += float(walk_pose["stretch"])
        if hero_motion.current == HeroMotionState.State.INTERACT:
            lean += float(facing) * 0.025 * sin(minf(1.0, hero_motion.age / 0.20) * PI)
        if not grounded and attack_time <= 0.0 and not block_held:
            # Rising and falling have different body shapes; feet stay anchored.
            lean = clampf(vel.x / 800.0, -0.12, 0.12)
            squash += -0.045 if vel.y < -50.0 else 0.035 if vel.y > 80.0 else 0.0
        if dash_time > 0.0 and attack_time <= 0.0 and not block_held:
            lean = 0.15 * float(facing)
            squash += 0.055
        if attack_time > 0.0:
            # Each weapon gives the survivor a different wind-up and follow-through.
            var windup := -0.10
            var follow := 0.16
            match attack_weapon_index:
                0: windup = -0.08; follow = 0.18 # blade
                1: windup = -0.22; follow = 0.26 # weight of hammer
                2: windup = -0.08; follow = 0.12 # quick alternating punches
                4: windup = 0.0; follow = 0.0 # level disc launcher
            var swing := lerpf(windup, follow, progress / 0.38) if progress < 0.38 else lerpf(follow, 0.0, (progress - 0.38) / 0.62)
            lean = swing * float(attack_facing)
            if attack_weapon_index == 1:
                squash += 0.04 * sin(progress * PI)
            elif attack_weapon_index == 2:
                lean += float([-0.08, 0.06, -0.04, 0.10, 0.0][fist_combo_step]) * float(attack_facing)
        if attack_time > 0.0 and attack_weapon_index == 4:
            lean = 0.0 # Keep the disc launcher arm horizontal while firing.
        var fists_mobility := weapon_index == 2 and not block_held and hero_hurt_time <= 0.0 and (dash_time > 0.0 or (not grounded and attack_time > 0.0) or (grounded and hero_land_time > 0.0 and attack_time <= 0.0))
        if (attack_time > 0.0 and attack_weapon_index == 2 and not block_held) or fists_mobility:
            lean = 0.0
            squash = 0.0 # These drawings supply the pose without deformation.
        var combat_facing: int = attack_facing if attack_time > 0 else facing
        var frame_id: int = [2,1,2,3][int(elapsed*10)%4] if walking else 0
        if not grounded: frame_id = 4
        if hero_hurt_time > 0: frame_id = 5
        if attack_time > 0: frame_id = 7 if progress < .38 else 8 if progress < .74 else 9
        if block_held: frame_id = 6
        var actor_transform := Transform2D(0.0,Vector2(float(combat_facing),1),0.0,hero.round())
        draw_set_transform_matrix(world_transform * actor_transform)
        if dash_time > 0: frame_id = 14
        if attack_time > 0 and not block_held:
            var swing_t := smoothstep(.18,.48,progress)-smoothstep(.59,.98,progress)
            var pull := sin(PI*clampf(progress/.36,0,1))
            var step_x := roundf(11*swing_t-5*pull)
            var swing_world := Transform2D((.055*swing_t-.06*pull)*combat_facing,Vector2(combat_facing,1),0,hero.round()+Vector2(step_x*combat_facing,0))
            draw_set_transform_matrix(world_transform*swing_world)
        Brass.hero(self,frame_id,attack_weapon_index if attack_time>0 else weapon_index,District.light(self,hero.x),progress)
        draw_set_transform_matrix(world_transform)
        if attack_time>0 and not block_held and progress>=.2 and progress<.93 and attack_weapon_index in [-1,0,1,2]:
            var phase=(progress-.2)/.73
            var point=hero+Vector2(combat_facing*10,-52)
            if attack_weapon_index==1:point=hero+Vector2(combat_facing*64,-6)
            if attack_weapon_index==2:point.x+=combat_facing*42
            arsenal.FX.cel(self,32+attack_weapon_index,phase,point,Vector2.ONE*(95 if attack_weapon_index==2 else 148),combat_facing)
    arsenal.draw(self)
    if injury_index() < 0: AnimationFX.hero(self)
    if fist_arc_time > 0.0 and injury_index() < 0 and options.quality > 0:
        var arc_frame := mini(3, int((1.0 - fist_arc_time / 0.13) * 4.0))
        var arc_cell := Vector2(fist_arcs_101.get_width() / 4.0, fist_arcs_101.get_height() / 3.0)
        draw_set_transform_matrix(world_transform * Transform2D(0.0, Vector2(float(fist_arc_facing), 1.0), 0.0, hero + Vector2(float(fist_arc_facing) * 26.0, -49.0)))
        var arc_size: float = [54.0, 68.0, 82.0][fist_arc_step]
        draw_texture_rect_region(fist_arcs_101, Rect2(0, -arc_size * 0.5, arc_size, arc_size), Rect2(arc_frame * arc_cell.x, fist_arc_step * arc_cell.y, arc_cell.x, arc_cell.y))
        draw_set_transform_matrix(world_transform)
    # Animated dust footprints, hit fragments, numbers and dash echoes.
    for footprint in footstep_fx:
        var fp: Vector2 = footprint["p"]
        draw_circle(fp + Vector2(0, -4), 7.0 * float(footprint["t"]) / 0.3, Color(0.7, 0.77, 0.8, float(footprint["t"]) * 0.5))
    for dp in debris_particles:
        var nail_pos: Vector2 = dp["p"]
        var nail_dir := Vector2(cos(elapsed * 9.0 + nail_pos.x), sin(elapsed * 9.0 + nail_pos.x))
        var nail_color := Color(0.82, 0.85, 0.82, minf(1.0, float(dp["t"]) * 2.0))
        draw_line(nail_pos - nail_dir * 4, nail_pos + nail_dir * 4, nail_color, 2)
        draw_line(nail_pos - nail_dir * 4 + Vector2(-nail_dir.y, nail_dir.x) * 2, nail_pos - nail_dir * 4 - Vector2(-nail_dir.y, nail_dir.x) * 2, nail_color, 2)
    for i in range(maxi(0, hero_trail.size() - (1 if options.quality == 0 else 3)), hero_trail.size()):
        var t := float(i + 1) / float(hero_trail.size() + 1)
        if weapon_index == 2:
            var ghost := Transform2D(0.0, Vector2(float(facing) * HERO_VISUAL_SCALE, HERO_VISUAL_SCALE), 0.0, hero_trail[i])
            draw_set_transform_matrix(world_transform * ghost)
            Brass.hero(self,14,weapon_index,Color(.5,.78,.85,.18*t))
            draw_set_transform_matrix(world_transform)
        else:
            draw_circle(hero_trail[i] + Vector2(0, -50), 13.0 * t, Color(0.3, 0.8, 1.0, 0.18 * t))
    for dn in damage_numbers:
        txt(str(dn["text"]), Vector2(float(dn["x"]) - 15, float(dn["y"])), 17, Color("ffe0aa", minf(1.0, float(dn["t"]) * 2.0)))
    if parry_window > 0.0:
        draw_arc(hero + Vector2(0, -55), 49, -PI * 0.85, PI * 0.85, 32, Color("fce49c"), 6)

    # Basement visibility: a small light around the player until eyes are activated.
    if sector_index() == 2 and vision_time <= 0.0:
        var radius := 105.0
        var left_edge := clampf(hero.x - radius, 0, W)
        var right_edge := clampf(hero.x + radius, 0, W)
        var top_edge := clampf(hero.y - 180.0, 0, 425)
        var bottom_edge := clampf(hero.y + 35.0, 0, 425)
        var darkness := Color(0.005, 0.01, 0.02, 0.68)
        draw_rect(Rect2(0, 0, W, top_edge), darkness)
        draw_rect(Rect2(0, bottom_edge, W, 425 - bottom_edge), darkness)
        draw_rect(Rect2(0, top_edge, left_edge, bottom_edge - top_edge), darkness)
        draw_rect(Rect2(right_edge, top_edge, W - right_edge, bottom_edge - top_edge), darkness)
        draw_rect(Rect2(left_edge, top_edge, right_edge-left_edge, bottom_edge-top_edge), Color(0, 0, 0, 0.35))
    if has_meta("trailer"): return
    # Keep the HUD steady even when the world shakes.
    draw_set_transform(Vector2.ZERO)
    # Compact industrial health gauge, with a legible percentage.
    var ratio := clampf(float(health) / float(max_health()), 0, 1)
    draw_colored_polygon(PackedVector2Array([Vector2(14, 14), Vector2(296, 14), Vector2(306, 24), Vector2(306, 70), Vector2(296, 80), Vector2(14, 80)]), Color("0b1722", 0.94))
    draw_polyline(PackedVector2Array([Vector2(14,14),Vector2(296,14),Vector2(306,24),Vector2(306,70),Vector2(296,80),Vector2(14,80),Vector2(14,14)]), Color("bd9871"), 2)
    draw_circle(Vector2(34, 44), 12, Color("4e2e2d"))
    draw_rect(Rect2(31, 36, 6, 16), Color("ffd0b1"))
    draw_rect(Rect2(26, 41, 16, 6), Color("ffd0b1"))
    txt("ЖИЗНЬ  %d / %d" % [health, max_health()], Vector2(55, 30), 13, Color("e3b59a"))
    draw_rect(Rect2(55, 38, 185, 14), Color("271c22"))
    draw_rect(Rect2(57, 40, 181 * ratio, 10), Color("e05f55") if ratio > 0.25 else Color("ff9b62"))
    draw_rect(Rect2(57, 40, 181 * ratio, 2), Color("ffe4c8", 0.65))
    draw_rect(Rect2(55, 38, 185, 14), Color("ae8874"), false, 1)
    txt("%d%%" % int(round(100.0 * ratio)), Vector2(247, 51), 16, Color("f9e7d1"))
    txt("%s  •  %02d" % [NAMES[sector_index()], room_display_number()], Vector2(27, 70), 13, Color("a9c3c9"))
    # Energy is independent of health and recovers after a short delay.
    draw_rect(Rect2(14, 83, 292, 27), Color("0b1722", 0.94))
    draw_rect(Rect2(14, 83, 292, 27), Color("628c95"), false, 1.0)
    txt("ЭНЕРГИЯ", Vector2(25, 101), 12, Color("a9d9df"))
    draw_rect(Rect2(97, 92, 110, 7), Color("233640"))
    draw_rect(Rect2(97, 92, 110 * energy / max_energy(), 7), Color("68d5e5"))
    txt("%d / %d" % [ceili(energy), ceili(max_energy())], Vector2(215, 101), 13, Color("d6f4f2"))
    # Separate small utility buttons leave the middle of the screen unobstructed.
    draw_texture_rect(ui_sprites["inventory"], Rect2(689, 16, 47, 47), false, Color(0.78, 0.8, 0.82, 0.86))
    draw_texture_rect(ui_sprites["quest"], Rect2(741, 16, 47, 47), false, Color(0.78, 0.8, 0.82, 0.86))
    draw_branch_door()
    if not is_endless_mode() and room == branch_anchor(4) and not has_cyber_arm():
        txt("ТЯЖЁЛЫЙ ЛЮК: НУЖНА КИБЕР-РУКА", Vector2(325, 102), 12, Color("e3c49c"))
    draw_minimap(Vector2(792, 16))
    draw_rect(Rect2(921, 16, 36, 48), Color(0.07, 0.09, 0.12, 0.76))
    draw_rect(Rect2(921, 16, 36, 48), Color("a17b59"), false, 1.5)
    txt("II", Vector2(929, 49), 20)
    if boss_active and enemy_alive:
        draw_rect(Rect2(280, 105, 410, 51), Color(0.06, 0.025, 0.025, 0.83))
        txt("БОСС: %s" % FactoryEnemies.BOSS_NAMES[boss_identity()], Vector2(296, 123), 14, Color("f5ad8b"))
        draw_ui_bar(Rect2(296, 129, 371, 12), float(enemy_hp) / float(maxi(1, enemy_max_health())), Color("d96755"), "")
        txt(beast_bosses.hint(boss_identity()), Vector2(297, 153), 12, Color("f3d5a9"))
    if not enemy_alive and turrets.is_empty() and recovery_stage == 0:
        txt("ПРОХОД ОТКРЫТ →", Vector2(739, 105), 16, Color("a6e6c3"))
    if story_prompt_alpha > 0.0:
        draw_rect(STORY_BUTTON, Color(0.035, 0.11, 0.13, 0.92 * story_prompt_alpha))
        draw_rect(STORY_BUTTON, Color("e3b47b", story_prompt_alpha), false, 1.0)
        txt(story_prompt_label, STORY_BUTTON.position + Vector2(35, 26), 16, Color("ffdcaf", story_prompt_alpha))

    if room_intro_time > 0.0 and not paused and tutorial_enabled:
        draw_rect(Rect2(339, 154, 295, 37), Color(0.02, 0.07, 0.10, 0.72))
        txt(room_intro_text(), Vector2(350, 179), 15, Color("ffd09a"))
    if notice_time > 0.0:
        draw_rect(Rect2(294, 202, 370, 35), Color(0.02, 0.10, 0.14, 0.83))
        txt(notice_text, Vector2(302, 226), 15, Color("b5efff"))
    # Consistent 2-row control grid. No control overlaps a neighbor.
    draw_circle(PAD_CENTER, 78 * control_scale, Color(0.0, 0.0, 0.0, 0.32))
    draw_arc(PAD_CENTER, 78 * control_scale, 0.0, TAU, 48, Color(0.7, 0.8, 0.84, 0.32), 2.0)
    draw_circle(PAD_CENTER + joystick_knob, 31 * control_scale, Color(0.015, 0.025, 0.035, 0.58))
    draw_arc(PAD_CENTER + joystick_knob, 31 * control_scale, 0, TAU, 32, Color(0.65, 0.79, 0.84, 0.48), 2.0)
    # Quick items: one baseline with identical spacing and hit areas.
    button(QUICK_HP, 26, "ЗЕЛЬЕ", med_potions > 0, -1.0, med_potions)
    button(QUICK_REPAIR, 26, "РЕМОНТ", repair_kits > 0 and health < max_health(), -1.0, repair_kits)
    button(QUICK_PARRY, 26, "ПАРИРОВАТЬ", parry_cooldown <= 0.0, parry_cooldown)
    # Skills aligned on fixed columns. Jump and attack share a vertical axis.
    button(SKILL_SHIELD, 26, "ИМПУЛЬС", has_implant("back", 1), pulse_cooldown)
    button(SKILL_DASH, 30, "РЫВОК", has_implant("legs", 3), dash_cooldown)
    button(SKILL_PULSE, 30, "ЗРЕНИЕ", has_implant("eyes", 2), vision_cooldown)
    button(ACTION_JUMP, 41, "ПРЫЖОК", true)
    button(ACTION_ATTACK, 47, "КЛЮЧ" if weapon_index < 0 else "УДАР", true, attack_cooldown)
    if attack_held and can_charge_attack():
        draw_arc(ACTION_ATTACK, 53, -PI / 2, -PI / 2 + TAU * clampf(attack_charge / CHARGE_SECONDS, 0, 1), 32, Color("ffe29b"), 4)
    if vision_time > 0:
        txt("ЗРЕНИЕ: %d С" % ceili(vision_time), Vector2(320, 72), 14, Color("98ebf0"))
    if map_visible:
        draw_world_map()
    if inventory_visible:
        draw_inventory()
    if paused:
        draw_rect(Rect2(0, 0, W, H), Color(0.0, 0.01, 0.02, 0.63))
        draw_rect(Rect2(285, 120, 390, 290), Color("14242c", 0.97))
        draw_rect(Rect2(285, 120, 390, 290), Color("a4876e"), false, 1.0)
        txt("ПАУЗА", Vector2(315, 165), 28, Color("f0b27c"))
        var labels := ["ПРОДОЛЖИТЬ", "НАСТРОЙКИ", "ГЛАВНОЕ МЕНЮ", "ВЫХОД ИЗ ИГРЫ"]
        for i in range(PAUSE_BUTTONS.size()):
            var rect: Rect2 = PAUSE_BUTTONS[i]
            var active := i == pause_selection
            draw_rect(rect, Color("345151") if active else Color("1c3339"))
            draw_rect(rect, Color("c6a17b") if active else Color("506362"), false, 1.0)
            txt(labels[i], rect.position + Vector2(15, 27), 17, Color("f4e7d2") if active else Color("bac9c1"))

func draw_ui_bar(rect: Rect2, ratio: float, fill_color: Color, label: String) -> void:
    draw_rect(rect, Color(0.15, 0.19, 0.24), true)
    draw_rect(rect, Color("8ba3b4"), false, 1.5)
    draw_rect(Rect2(rect.position, Vector2(rect.size.x * clampf(ratio, 0.0, 1.0), rect.size.y)), fill_color, true)
    txt(label, rect.position + Vector2(-2, -4), 12, Color("cfe4ea"))

func draw_branch_door() -> void:
    if branch_destination(room) < 0 or enemy_alive or not turrets.is_empty(): return
    draw_rect(Rect2(325, 84, 166, 38), Color("392c34"))
    draw_rect(Rect2(325, 84, 166, 38), Color("b58360"), false, 2)
    txt("ПРОХОД  •  G", Vector2(344, 109), 15, Color("c4efee"))

func draw_minimap(origin: Vector2) -> void:
    draw_rect(Rect2(origin.x - 7, origin.y - 7, 124, 83), Color(0.02, 0.05, 0.07, 0.92))
    txt("КАРТА 10×10", origin + Vector2(2, 10), 12, Color("aee9ff"))
    for i in range(WORLD_ROOMS):
        if not explored_sectors.has(i) and i != room: continue
        var loc := room_map_cell(i)
        var xy := origin + Vector2(4 + loc.x * 10.5, 20 + loc.y * 5.2)
        draw_rect(Rect2(xy, Vector2(8, 4)), Color("6edaff") if i == room else Color("b5a07a") if BOSS_ROOMS.has(i) else Color("5d8991"))

func draw_button_icon(pos: Vector2, caption: String, enabled: bool) -> void:
    var col := Color("d8e6ed") if enabled else Color("6d7a84")
    match caption:
        "LEFT":
            draw_line(pos + Vector2(8, -11), pos + Vector2(-9, 0), col, 4)
            draw_line(pos + Vector2(-9, 0), pos + Vector2(8, 11), col, 4)
        "RIGHT":
            draw_line(pos + Vector2(-8, -11), pos + Vector2(9, 0), col, 4)
            draw_line(pos + Vector2(9, 0), pos + Vector2(-8, 11), col, 4)
        "ПРЫЖОК":
            draw_line(pos + Vector2(0, 14), pos + Vector2(0, -14), col, 4)
            draw_line(pos + Vector2(0, -14), pos + Vector2(-10, -3), col, 4)
            draw_line(pos + Vector2(0, -14), pos + Vector2(10, -3), col, 4)
        "КЛЮЧ":
            draw_line(pos + Vector2(-12, 14), pos + Vector2(8, -6), col, 6)
            draw_line(pos + Vector2(2, -10), pos + Vector2(10, -2), col, 4)
            draw_line(pos + Vector2(2, -10), pos + Vector2(4, -17), col, 4)
            draw_line(pos + Vector2(10, -2), pos + Vector2(17, -4), col, 4)
        "УДАР":
            if weapon_index == 1:
                draw_line(pos + Vector2(-9, 12), pos + Vector2(7, -7), col, 4)
                draw_line(pos + Vector2(1, -13), pos + Vector2(14, -2), col, 7)
            elif weapon_index == 2:
                draw_circle(pos, 10, col)
                draw_line(pos + Vector2(-6, -2), pos + Vector2(6, -2), Color("26333a"), 2)
            elif weapon_index == 4:
                draw_arc(pos, 12, 0, TAU, 24, col, 4)
                draw_circle(pos, 3, col)
            else:
                draw_line(pos + Vector2(-9, 12), pos + Vector2(11, -12), col, 4)
                draw_line(pos + Vector2(5, -13), pos + Vector2(12, -13), col, 2)
        "РЫВОК":
            for i in range(3): draw_line(pos + Vector2(-12 + i * 7, -6), pos + Vector2(2 + i * 7, -6), col, 3)
            draw_circle(pos + Vector2(10, 2), 5, col)
        "ЩИТ":
            draw_colored_polygon(PackedVector2Array([pos + Vector2(0, -13), pos + Vector2(12, -6), pos + Vector2(9, 10), pos + Vector2(0, 16), pos + Vector2(-9, 10), pos + Vector2(-12, -6)]), col)
        "ЗРЕНИЕ":
            draw_arc(pos, 13, PI * 0.15, PI * 0.85, 16, col, 3)
            draw_arc(pos, 13, PI * 1.15, PI * 1.85, 16, col, 3)
            draw_circle(pos, 4, col)
        "ИМПУЛЬС":
            draw_line(pos + Vector2(-6, -15), pos + Vector2(4, -2), col, 4)
            draw_line(pos + Vector2(4, -2), pos + Vector2(-2, -2), col, 4)
            draw_line(pos + Vector2(-2, -2), pos + Vector2(6, 15), col, 4)
        "МИНА":
            draw_circle(pos, 10, col)
            for i in range(8):
                var a := TAU * float(i) / 8.0
                draw_line(pos + Vector2(cos(a), sin(a)) * 10, pos + Vector2(cos(a), sin(a)) * 15, col, 2)
        "ЗЕЛЬЕ":
            draw_circle(pos + Vector2(0, 2), 9, Color("c45c59") if enabled else col)
            draw_rect(Rect2(pos.x - 5, pos.y - 12, 10, 6), col)
        "ПАРИРОВАТЬ":
            draw_arc(pos, 12, PI, TAU, 16, col, 3)
            draw_line(pos + Vector2(-10, 3), pos + Vector2(0, 12), col, 3)
        "РЕМОНТ":
            draw_rect(Rect2(pos.x - 9, pos.y - 5, 18, 10), col, true)
            draw_rect(Rect2(pos.x - 5, pos.y - 9, 10, 18), col, true)
        _:
            draw_circle(pos, 7, col)

func button(pos: Vector2, radius: float, caption: String, enabled: bool = true, cooldown: float = -1.0, amount: int = -1) -> void:
    radius *= control_scale
    var base := Color(0.0, 0.0, 0.0, 0.48) if enabled else Color(0.0, 0.0, 0.0, 0.25)
    draw_circle(pos + Vector2(0, 2), radius + 2, Color(0.025, 0.027, 0.033, 0.50))
    draw_circle(pos, radius, base)
    draw_arc(pos, radius, 0, TAU, 36, Color(0.74, 0.84, 0.86, 0.45) if enabled else Color(0.4, 0.45, 0.47, 0.25), 2.5)
    if cooldown > 0.0:
        var frac := clampf(cooldown / 6.0, 0.0, 1.0)
        draw_arc(pos, radius - 4, -PI / 2, -PI / 2 + TAU * frac, 32, Color(0.12, 0.2, 0.28, 0.88), 6)
    draw_button_icon(pos + Vector2(0, -8), caption, enabled)
    var label := "<" if caption == "LEFT" else ">" if caption == "RIGHT" else caption
    if caption == "ЗЕЛЬЕ": label = "HP"
    if caption == "ПАРИРОВАТЬ": label = "БЛОК"
    var size := 10 if label.length() > 5 else 11 if label.length() > 2 else 14
    var width := UI_FONT.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
    txt(label, pos + Vector2(-width / 2.0, radius * 0.56), size, Color("dbe8ed") if enabled else Color("73808a"))
    if amount >= 0:
        var small := str(amount)
        var sw := UI_FONT.get_string_size(small, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
        txt(small, pos + Vector2(-sw / 2.0, -radius + 10), 10, Color("7fe7ff") if enabled else Color("6c7a85"))