extends Node2D
## First chapter preview: everything is drawn at 480×270, then enlarged 2×.
static var HERO = preload("res://scripts/sprite_bank.gd").sprite(preload("res://art/opening_hero_86.png"), true)
const FACTORY = preload("res://art/opening_factory_86.png")
const DOOR = preload("res://art/opening_door_89.png")
const DOOR_FRAMES := [[134,59,370,621], [696,44,336,646], [1294,29,256,667], [1872,28,168,668]]
const DOOR_TOP := 109.0
const DOOR_HEIGHT := 86.0
const DOOR_HINGE := 390.0
const FRAMES := [
 [109,16,130,278],[406,16,134,278],[702,16,150,277],[989,19,188,275],
 [93,333,150,270],[407,333,129,270],[712,333,141,272],[1024,331,124,273],
 [106,645,126,275],[401,645,143,275],[702,645,154,275],[1009,644,155,275],
 [102,961,156,270],[397,964,182,267],[674,971,213,260],[963,976,241,256]]
var time := 0.0
var effect_quality := 1
var effect_intensity := 1.0

func _ready() -> void:
    texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func pose_at(t: float) -> int:
    if t < 4.0: return posmod(int(t * 12.0), 8)
    if t < 5.0: return 8
    if t < 5.5: return 9
    if t < 6.0: return 10
    if t < 8.4: return 11
    if t < 9.4: return 8
    if t < 10.3: return 12
    if t < 11.0: return 13
    if t < 11.8: return 14
    if t < 13.7: return 15
    if t < 16.5: return posmod(int((t - 13.7) * 12.0), 8)
    return 8

func hero_x(t: float) -> float:
    if t < 4.0: return minf(284.0, 92.0 + floorf(t * 12.0) * 4.0)
    if t < 9.4: return 284.0
    if t < 10.3: return 284.0 + roundf(clampf((t - 9.4) / 0.9, 0.0, 1.0) * 31.0)
    if t < 13.7: return 315.0 + roundf(clampf((t - 10.7) / 3.0, 0.0, 1.0) * 9.0)
    return minf(352.0, 324.0 + floorf((t - 13.7) * 12.0) * 3.0)

func draw_hero_pose(frame: int, x: float, tint: Color, alpha: float, breath: float) -> void:
    if alpha <= 0.0: return
    var r: Array = FRAMES[frame]
    var scale_value := 84.0 / 278.0
    var width := roundf(float(r[2]) * scale_value)
    var height := roundf(float(r[3]) * scale_value)
    var color := tint
    color.a *= alpha
    var left := roundf(x - width / 2)
    # Move only the torso/head during idle. Both source bands keep their size.
    var split_src := floorf(float(r[3]) * 0.62)
    var split_dst := roundf(height * 0.62)
    draw_texture_rect_region(HERO, Rect2(left, 195 - height + breath, width, split_dst), Rect2(r[0], r[1], r[2], split_src), color)
    draw_texture_rect_region(HERO, Rect2(left, 195 - height + split_dst, width, height - split_dst), Rect2(r[0], r[1] + split_src, r[2], r[3] - split_src), color)

func door_progress(t: float) -> float:
    # The hand reaches the lever first; a heavy leaf then accelerates slowly.
    return smoothstep(0.0, 1.0, clampf((t - 10.95) / 2.7, 0.0, 1.0))

func draw_door_leaf(progress: float, lamp_on: bool) -> void:
    var width := roundf(51.0 - 41.0 * progress)
    var position := progress * 3.0
    var index := clampi(int(floorf(position)), 0, 3)
    var next := mini(index + 1, 3)
    var mix := position - float(index)
    var tint := Color(1.0, 0.92, 0.91) if lamp_on else Color(0.91, 0.91, 0.93)
    var rect: Array = DOOR_FRAMES[index]
    var target := Rect2(DOOR_HINGE - width, DOOR_TOP, width, DOOR_HEIGHT)
    draw_texture_rect_region(DOOR, target, Rect2(rect[0], rect[1], rect[2], rect[3]), tint)
    if next != index and mix > 0.0:
        var following: Array = DOOR_FRAMES[next]
        draw_texture_rect_region(DOOR, target, Rect2(following[0], following[1], following[2], following[3]), Color(tint, mix))

func _draw() -> void:
    draw_rect(Rect2(0, 0, 480, 270), Color("111821"))
    var zoom := 2.0 if time >= 5.3 and time < 13.7 else 1.0
    var follow := roundf(clampf((hero_x(time) - 160.0) * 0.14, 0.0, 20.0))
    var camera := Vector2(-490, -180) if zoom == 2.0 else Vector2(-follow, 0)
    draw_set_transform(camera, 0.0, Vector2(zoom, zoom))
    # The pixel-art factory is a fixed background; door, weather and lights
    # are separate animated elements rendered at the same low resolution.
    draw_texture_rect(FACTORY, Rect2(0, -27, 480, 270), false)
    # Extend the last piece of wall beyond the panning camera's right edge.
    draw_texture_rect_region(FACTORY, Rect2(480, -27, 21, 270), Rect2(float(FACTORY.get_width()) - 73.0, 0, 73.0, float(FACTORY.get_height())))
    # Two translucent distant structures move more slowly than the camera.
    for layer in range(2):
        var offset := roundf(follow * (0.18 if layer == 0 else 0.40))
        var base := 15.0 + layer * 95.0 + offset
        draw_rect(Rect2(base, 133 - layer * 14, 2, 42 + layer * 14), Color(0.19, 0.25, 0.33, 0.34))
        draw_rect(Rect2(base - 12, 140 - layer * 14, 28, 2), Color(0.19, 0.25, 0.33, 0.34))
    # Fine irregular cracks and damp streaks add wear without covering the art.
    var cracks := [
        PackedVector2Array([Vector2(312, 105), Vector2(315, 111), Vector2(312, 116), Vector2(316, 121), Vector2(313, 127)]),
        PackedVector2Array([Vector2(447, 120), Vector2(444, 125), Vector2(448, 130), Vector2(446, 136), Vector2(451, 140)])]
    for crack in cracks:
        draw_polyline(crack, Color(0.07, 0.075, 0.10, 0.62), 1.0)
    for i in range(5):
        var sx := float(307 + i * 34)
        var sy := float(105 + (i * 11) % 22)
        draw_rect(Rect2(sx, sy, 1, 14 + (i * 7) % 21), Color(0.17, 0.10, 0.10, 0.18))
    var lamp_on := fposmod(time + 1.5, 7.7) < 7.45
    # The existing painted masonry and iron frame remain visible around the
    # actual opening. Two textured leaves fit inside that opening.
    var closed: Array = DOOR_FRAMES[0]
    var fixed_tint := Color(1.0, 0.92, 0.91) if lamp_on else Color(0.91, 0.91, 0.93)
    draw_texture_rect_region(DOOR, Rect2(390, DOOR_TOP, 50, DOOR_HEIGHT), Rect2(closed[0], closed[1], closed[2], closed[3]), fixed_tint)
    var open := door_progress(time)
    draw_door_leaf(open, lamp_on)
    # Small opaque pixel layers, rather than a bright blurred outline.
    if lamp_on:
        draw_rect(Rect2(325, 105, 37, 40), Color(0.65, 0.10, 0.10, 0.035))
        draw_rect(Rect2(328, 108, 22, 27), Color(0.75, 0.13, 0.11, 0.05))
    draw_rect(Rect2(0, 195, 501, 2), Color("89958d"))
    draw_rect(Rect2(0, 243, 501, 27), Color("141e27"))
    # Wind moves separate grass pixels; the collision surface stays fixed.
    for i in range(10):
        var gx := float(12 + i * 31)
        var sway := roundf(sin(time * 1.3 + i * 0.8) * 2.0 * effect_intensity)
        draw_line(Vector2(gx, 195), Vector2(gx + sway, 189 - i % 3), Color("536b60"), 1.0)
        draw_line(Vector2(gx, 195), Vector2(gx - 2 + sway, 191), Color("485f55"), 1.0)
    # Low-opacity fog and dust animate behind the actor.
    for i in range(0 if effect_intensity <= 0.0 else 3 + effect_quality):
        var fog_x := floorf(fposmod(float(i * 127) + time * (1.3 + i * 0.2), 620.0) - 70.0)
        draw_rect(Rect2(fog_x, 172 + i * 3, 55, 2), Color(0.52, 0.62, 0.69, 0.035 * effect_intensity))
    for i in range(0 if effect_intensity <= 0.0 else 4 + effect_quality * 4):
        var dust_x := floorf(fposmod(float(i * 73) + time * 3.0, 480.0))
        var dust_y := floorf(95.0 + fposmod(float(i * 41) - time * 4.0, 90.0))
        draw_rect(Rect2(dust_x, dust_y, 1, 1), Color(0.70, 0.76, 0.80, 0.20 * effect_intensity))
    # Pixel rain particles are advanced independently of the camera.
    for i in range(0 if effect_intensity <= 0.0 else 20 + effect_quality * 22):
        var x := floorf(fposmod(float(i * 53) - time * 24.0, 510.0))
        var y := floorf(fposmod(float(i * 79) + time * 105.0, 205.0))
        draw_rect(Rect2(x, y, 1, 5), Color(0.45, 0.63, 0.78, 0.55 * effect_intensity))
        if y >= 192.0:
            var spread := 1.0 + floorf((y - 192.0) * 0.5)
            draw_rect(Rect2(x - spread, 194, 1, 1), Color(0.66, 0.80, 0.89, 0.65 * effect_intensity))
            draw_rect(Rect2(x + spread, 194, 1, 1), Color(0.66, 0.80, 0.89, 0.65 * effect_intensity))
    var frame := pose_at(time)
    var x := hero_x(time)
    var fade_out := 1.0 - clampf((time - 16.0) / 1.0, 0.0, 1.0)
    var light := clampf(1.0 - absf(x - 352.0) / 95.0, 0.0, 1.0) * (0.16 if lamp_on else 0.03)
    var tint := Color.WHITE.lerp(Color(1.0, 0.55, 0.48), light)
    var idle := (time >= 4.0 and time < 5.0) or (time >= 8.4 and time < 9.4)
    var breath := -1.0 if idle and sin(time * 2.3) > 0.0 else 0.0
    var previous := pose_at(maxf(0.0, time - 1.0 / 12.0))
    var blend := clampf(fposmod(time * 12.0, 1.0) * 3.0, 0.0, 1.0) if frame != previous else 1.0
    if frame != previous: draw_hero_pose(previous, x, tint, fade_out * (1.0 - blend), breath)
    draw_hero_pose(frame, x, tint, fade_out * blend, breath)
    # The opened leaf is in front of the actor while he enters.
    if time >= 14.3:
        draw_door_leaf(open, lamp_on)
    draw_set_transform(Vector2.ZERO)
    # Fast fades hide the cuts while preserving integer scaling in each shot.
    var cut_fade := 0.0
    for cut in [5.3, 13.7]:
        cut_fade = maxf(cut_fade, maxf(0.0, 1.0 - absf(time - cut) / 0.22))
    cut_fade = maxf(cut_fade, clampf((time - 17.0) / 0.8, 0.0, 1.0))
    if cut_fade > 0.0: draw_rect(Rect2(0, 0, 480, 270), Color(0, 0, 0, cut_fade))
