extends RefCounted
## Five readable, avoidable arena hazards. Instantiate once on the game node.
const PERIOD := 8.0
const WARNING_START := 5.8
const IMPACT_START := 7.2
const LABELS := ["СЕТЬ ПАУКА", "ПРОРЫВ ТРУБ", "ОПАСНАЯ ЗОНА", "УДАРНАЯ ВОЛНА", "РЕЖУЩИЕ ЛУЧИ"]
const COLORS := [Color("f0b36a"), Color("f28d59"), Color("83d7f0"), Color("85dcd3"), Color("d5a9fc")]
var elapsed := 0.0
var fired := false
var target_x := 480.0
var previous_id := -1
var enabled := true

func reset() -> void:
    elapsed = 0.0
    fired = false
    target_x = 480.0
    previous_id = -1

func update(game: Node, delta: float) -> void:
    if not enabled or game.mode != "play" or game.paused or not game.enemy_alive or not game.boss_active:
        return
    var id: int = clampi(game.boss_identity(), 0, 4)
    if id != previous_id:
        reset()
        previous_id = id
    var old_phase := fposmod(elapsed, PERIOD)
    elapsed += delta
    var phase := fposmod(elapsed, PERIOD)
    if phase < old_phase:
        fired = false
    # Lock aim once at the beginning of the warning; never track the player afterwards.
    if old_phase < WARNING_START and phase >= WARNING_START:
        target_x = clampf(game.hero.x, 110.0, 850.0)
    if not fired and phase >= IMPACT_START:
        fired = true
        var hit := false
        match id:
            0:
                # Spider's web covers a fixed 150-pixel area; step sideways or jump.
                hit = absf(game.hero.x - target_x) < 75 and game.hero.y > game.FLOOR - 95
            1:
                # Three fixed steam vents leave wide gaps.
                for x in [260.0, 480.0, 700.0]:
                    if absf(game.hero.x - x) < 35 and game.hero.y > game.FLOOR - 135: hit = true
            2:
                # Aimed pulse gives enough warning to leave its marked landing zone.
                hit = absf(game.hero.x - target_x) < 65 and game.hero.y > game.FLOOR - 155
            3:
                # A floor wave is avoided by jumping.
                hit = game.hero.y > game.FLOOR - 45
            4:
                # Two blades leave three clear lanes.
                for x in [320.0, 640.0]:
                    if absf(game.hero.x - x) < 28: hit = true
        if hit:
            game.apply_damage(target_x if id in [0, 2] else game.enemy_x)

func draw(game: CanvasItem) -> void:
    if not enabled or previous_id < 0:
        return
    var phase := fposmod(elapsed, PERIOD)
    if phase < WARNING_START:
        return
    var id := previous_id
    var impact := phase >= IMPACT_START
    var alpha := 0.34 if impact else 0.15 + 0.12 * absf(sin(elapsed * 10))
    var color := Color(COLORS[id], alpha)
    var floor_y: float = game.FLOOR
    match id:
        0:
            game.draw_rect(Rect2(target_x - 75, floor_y - 6, 150, 8), color)
            game.draw_arc(Vector2(target_x, floor_y - 5), 65, PI, TAU, 20, color, 4)
        1:
            for x in [260.0, 480.0, 700.0]:
                game.draw_rect(Rect2(x - 35, floor_y - (100 if impact else 10), 70, 100 if impact else 10), color)
        2:
            game.draw_rect(Rect2(target_x - 65, floor_y - (155 if impact else 8), 130, 155 if impact else 8), color)
        3:
            game.draw_rect(Rect2(0, floor_y - (40 if impact else 6), 960, 40 if impact else 6), color)
        4:
            for x in [320.0, 640.0]:
                game.draw_rect(Rect2(x - (28 if impact else 4), 100, 56 if impact else 8, floor_y - 100), color)
    game.draw_string(Localizer.font(ThemeDB.fallback_font), Vector2(365, 154), Localizer.translate(LABELS[id]), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(COLORS[id], 0.9))
