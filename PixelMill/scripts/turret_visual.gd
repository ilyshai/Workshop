extends RefCounted
## Visual-only turret renderer for the existing timer-driven projectile system.
## Integrate: var turret_visual = preload("res://scripts/turret_visual.gd").new()
## enter_room(): turret_visual.reset()
## After update_level_systems(delta): turret_visual.update(turrets, delta)
## Replace the turret drawing loop with: turret_visual.draw(self, turret, hero.x, FLOOR, elapsed)
## Call draw only inside Node2D._draw. This module never shoots or changes damage.
var states: Dictionary = {}

func reset() -> void:
    states.clear()

func update(turrets: Array, delta: float) -> void:
    var active := {}
    for turret in turrets:
        var x: float = float(turret["x"])
        var timer: float = float(turret["timer"])
        var state: Dictionary = states.get(x, {"last": timer, "recoil": 0.0})
        var previous: float = float(state["last"])
        var recoil := maxf(0.0, float(state["recoil"]) - delta)
        # The timer jumps from near zero to 2.4+ only when the existing AI fires.
        if previous < 0.5 and timer > previous + 1.0:
            recoil = 0.28
        state["last"] = timer
        state["recoil"] = recoil
        states[x] = state
        active[x] = true
    # Forget removed turrets, so a new turret at the same position cannot inherit flash.
    for x in states.keys():
        if not active.has(x): states.erase(x)

func draw(game: CanvasItem, turret: Dictionary, hero_x: float, floor_y: float, elapsed: float, world: Transform2D = Transform2D.IDENTITY) -> void:
    var x: float = float(turret["x"])
    var timer: float = float(turret["timer"])
    var hit_flash: float = float(turret.get("flash", 0.0))
    var hp: int = int(turret.get("hp", 2))
    var dir := 1.0 if hero_x > x else -1.0
    var charge := clampf((0.8 - timer) / 0.8, 0.0, 1.0) if absf(hero_x - x) < 540.0 else 0.0
    var state: Dictionary = states.get(x, {})
    var recoil: float = clampf(float(state.get("recoil", 0.0)) / 0.28, 0.0, 1.0)
    var base := Vector2(x, floor_y)
    var center := base + Vector2(-dir * recoil * 7.0, -67.0)
    var pale := Color("d6faff")
    var shell := Color("dd9a77") if hit_flash > 0 else Color("394754")
    var core := Color("ffefb0") if hit_flash > 0 else Color("6cd8f3").lerp(Color("ffbd72"), charge)
    # The foot stays planted while the gun assembly kicks back from a shot.
    var orientation := -1.0 if dir > 0 else 1.0
    var art_size: Vector2 = game.turret_art.get_size()
    var split := 0.67
    var tint := Color("ffc7b2") if hit_flash > 0.0 else Color.WHITE
    var target := Rect2(-66, -128, 132, 128)
    game.draw_set_transform_matrix(world * Transform2D(0.0, Vector2(orientation, 1.0), 0.0, base))
    game.draw_texture_rect_region(game.turret_art, Rect2(target.position.x, target.position.y + target.size.y * split, target.size.x, target.size.y * (1.0 - split)), Rect2(0, art_size.y * split, art_size.x, art_size.y * (1.0 - split)), tint)
    game.draw_set_transform_matrix(world * Transform2D(0.0, Vector2(orientation, 1.0), 0.0, base + Vector2(-dir * recoil * 7.0, 0)))
    game.draw_texture_rect_region(game.turret_art, Rect2(target.position.x, target.position.y, target.size.x, target.size.y * split), Rect2(0, 0, art_size.x, art_size.y * split), tint)
    game.draw_set_transform_matrix(world)
    var core_pos := center + Vector2(-dir * 4, -4)
    game.draw_circle(core_pos, 4 + charge * 3, Color(core, 0.35 + charge * 0.45))
    game.draw_rect(Rect2(x - 20, floor_y - 121, 40, 4), Color("242b32"))
    game.draw_rect(Rect2(x - 20, floor_y - 121, 40 * clampf(float(hp) / float(maxi(1, int(turret.get("max_hp", 2)))), 0, 1), 4), Color("f1a474"))
    if charge > 0.0:
        # Pulses and a dotted aim line announce the impending shot.
        var muzzle_center := center + Vector2(dir * 43.0, 0)
        var gap := 12.0 - charge * 8.0
        for side in [-1.0, 1.0]:
            var jaw := muzzle_center + Vector2(0, side * gap)
            game.draw_line(jaw + Vector2(-dir * 7, 0), jaw, Color("80e9ff", 0.35 + charge * 0.6), 3)
        var radius := 17.0 + sin(elapsed * 14.0) * (1.5 + charge * 2.0)
        game.draw_arc(center, radius, -PI * 0.5, -PI * 0.5 + TAU * charge, 24, Color("ffcb8a", 0.4 + charge * 0.45), 2)
        for i in range(5):
            var a := elapsed * 4.0 + float(i) * TAU / 5.0
            var radial := 28.0 - charge * 16.0
            var dot := center + Vector2(cos(a), sin(a)) * radial
            game.draw_line(dot, dot + (center - dot).normalized() * (4 + charge * 5), Color("83e7ff", charge * 0.8), 2)
    if recoil > 0.0:
        var muzzle := center + Vector2(dir * 43.0, 0)
        game.draw_line(muzzle, muzzle + Vector2(dir * (8 + 22 * recoil), 0), Color("fff4b0", recoil * 0.9), 5)
        game.draw_circle(muzzle, 5 + 7 * recoil, Color("ffb965", recoil * 0.4))
        for i in range(3):
            var angle := float(i - 1) * 0.52
            game.draw_line(muzzle, muzzle + Vector2(dir * cos(angle), sin(angle)) * (12 + recoil * 13), Color("ffd3a0", recoil * 0.8), 2)
