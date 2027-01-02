extends RefCounted
# Four separately sampled artwork layers. Source crops remain within texture bounds,
# so movement over the finite room never requires a repeated image or exposes a gap.
const SKY: Texture2D = preload("res://art/yard_sky_104.png")
const FAR: Texture2D = preload("res://art/yard_far_104.png")
const MID: Texture2D = preload("res://art/yard_mid_104.png")
const NEAR: Texture2D = preload("res://art/yard_near_104.png")
const VIEW := Rect2(0, 0, 960, 334)

static func source_for(texture: Texture2D, camera: float, rate: float, y_fraction: float, wind: float = 0.0, height: float = 334.0) -> Rect2:
    var w := float(texture.get_width())
    var h := float(texture.get_height())
    var sw := w * 0.80
    var sh := minf(h, sw * height / 960.0)
    var max_x := w - sw
    var offset := -(camera - 480.0) * (1.0 - rate) * sw / 960.0 + wind
    var sx := clampf(max_x * 0.5 + offset, 0.0, max_x)
    var sy := clampf((h - sh) * y_fraction, 0.0, h - sh)
    return Rect2(roundf(sx), roundf(sy), roundf(sw), roundf(sh))

static func draw(c: CanvasItem, time: float, camera: float) -> void:
    c.draw_texture_rect_region(SKY, VIEW, source_for(SKY, camera, 0.08, 0.30, sin(time * 0.035) * 12.0))
    c.draw_texture_rect_region(FAR, VIEW, source_for(FAR, camera, 0.23, 1.0), Color(0.67, 0.66, 0.75, 0.73))
    var mid_view := Rect2(0, 100, 960, 234)
    c.draw_texture_rect_region(MID, mid_view, source_for(MID, camera, 0.48, 0.15, 0.0, 234.0), Color(0.49, 0.47, 0.53, 0.54))
    var near_view := Rect2(0, -70, 960, 290)
    var near_src := source_for(NEAR, camera, 0.76, 0.0, 0.0, 290.0)
    c.draw_texture_rect_region(NEAR, near_view, near_src, Color(0.68, 0.63, 0.67, 0.62))
    # Subdued haze and rare red warning-light glints; no gameplay collision.
    c.draw_rect(VIEW, Color(0.025, 0.02, 0.07, 0.20))
    for i in range(3):
        var x := 140.0 + i * 320.0 + sin(time * 0.15 + i) * 4.0
        var y := 110.0 - fposmod(time * 5.0 + i * 13.0, 46.0)
        c.draw_rect(Rect2(roundf(x), roundf(y), 10, 2), Color(0.48, 0.45, 0.55, 0.08))
    var flash := 0.08 + 0.07 * maxf(0.0, sin(time * 1.8))
    for lamp_fraction in [500.0 / 2172.0, 1690.0 / 2172.0]:
        var x: float = (float(lamp_fraction) * NEAR.get_width() - near_src.position.x) * near_view.size.x / near_src.size.x
        var y := near_view.position.y + (405.0 * NEAR.get_height() / 724.0 - near_src.position.y) * near_view.size.y / near_src.size.y
        if x > 0.0 and x < 960.0 and y > 0.0 and y < 334.0:
            c.draw_circle(Vector2(roundf(x), roundf(y)), 6, Color(0.85, 0.16, 0.12, flash))
    var spark_age := fposmod(time + 1.7, 7.0)
    if spark_age < 0.35:
        for j in range(3):
            c.draw_rect(Rect2(705 + j * 3 + spark_age * 10, 220 + j * 2 + spark_age * 9, 2, 2), Color(1.0, 0.55, 0.24, 0.35 * (1.0 - spark_age / 0.35)))
    # Existing surface underlay matches the original backdrop; the ground and
    # decorative props are still drawn by their unchanged systems afterwards.
    c.draw_rect(Rect2(0, 334, 960, 206), Color("14212b"))
    c.draw_line(Vector2(0, 334), Vector2(960, 334), Color("e6ae70", 0.65), 2.0)
    c.draw_line(Vector2(0, 344), Vector2(960, 344), Color(0.63, 0.67, 0.66, 0.16), 1.0)
