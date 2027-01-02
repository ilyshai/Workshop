extends RefCounted
# A modular prop atlas and five floor tile families; draw-only, with no collision.
const PROPS: Texture2D = preload("res://art/location_props_103.png")
const TILES: Texture2D = preload("res://art/location_tiles_103.png")
const PROP_RECTS := [
    [Rect2(26,87,309,215), Rect2(376,167,300,135), Rect2(797,32,156,275)],
    [Rect2(29,365,283,238), Rect2(358,380,324,210), Rect2(750,380,230,224)],
    [Rect2(44,658,247,263), Rect2(362,688,298,208), Rect2(726,685,283,200)],
    [Rect2(20,965,294,219), Rect2(347,957,323,231), Rect2(688,952,309,228)],
    [Rect2(21,1288,319,208), Rect2(354,1269,315,228), Rect2(708,1273,296,222)]
]
const TILE_RECTS := [Rect2(585,60,607,135), Rect2(585,241,607,130), Rect2(585,412,607,125), Rect2(585,583,607,116), Rect2(585,750,607,110)]
const WIDTHS := [[185.0,130.0,56.0],[118.0,200.0,110.0],[120.0,165.0,115.0],[145.0,160.0,130.0],[180.0,140.0,125.0]]
const CENTERS := [[170.0,460.0,770.0],[185.0,475.0,760.0],[200.0,490.0,780.0],[210.0,480.0,750.0],[190.0,480.0,760.0]]
const BOTTOMS := [[329.0,330.0,330.0],[330.0,192.0,330.0],[302.0,180.0,175.0],[330.0,130.0,330.0],[330.0,330.0,330.0]]

static func draw(c: CanvasItem, zone: int, room: int, time: float, camera: float) -> void:
    var z := clampi(zone, 0, 4)
    var tint: Color = [Color(0.07,0.09,0.20,0.34), Color(0.06,0.08,0.15,0.26), Color(0.025,0.12,0.11,0.28), Color(0.09,0.06,0.18,0.25), Color(0.07,0.08,0.16,0.32)][z]
    c.draw_rect(Rect2(0, 0, 960, 334), tint)
    var tile: Rect2 = TILE_RECTS[z]
    var tile_h := 160.0 * tile.size.y / tile.size.x
    for i in range(6):
        c.draw_texture_rect_region(TILES, Rect2(i * 160.0, 334.0, 160.0, tile_h), tile)
    # A far prop moves more slowly than world-space scenery as the camera moves.
    var shift := clampf((camera - 480.0) * 0.035, -18.0, 18.0)
    var far_src: Rect2 = PROP_RECTS[z][0]
    var far_w := 72.0
    var far_h := far_w * far_src.size.y / far_src.size.x
    c.draw_texture_rect_region(PROPS, Rect2(650.0 + shift, 330.0 - far_h, far_w, far_h), far_src, Color(0.70, 0.72, 0.79, 0.25))
    for i in range(3):
        var src: Rect2 = PROP_RECTS[z][i]
        var w: float = WIDTHS[z][i]
        var h := w * src.size.y / src.size.x
        var x: float = CENTERS[z][i] + float((room % 3) - 1) * 12.0
        var bottom: float = BOTTOMS[z][i]
        c.draw_texture_rect_region(PROPS, Rect2(x - w * 0.5, bottom - h, w, h), src, Color(0.82, 0.84, 0.90, 0.88))
    # Bounded, screen-safe environmental accents; existing weather remains active.
    if z == 1:
        for i in range(3):
            var age := fposmod(time * 1.7 + i * 0.33, 1.0)
            c.draw_rect(Rect2(223 + i * 4, 307 - age * 12, 2, 2), Color(1.0, 0.60, 0.25, (1.0 - age) * 0.48))
    elif z == 2:
        for i in range(3):
            var y := 182.0 + fposmod(time * 20.0 + i * 31.0, 140.0)
            c.draw_rect(Rect2(430 + i * 52, y, 1, 3), Color(0.54, 0.78, 0.66, 0.3))
    elif z == 3:
        var a := 0.18 + 0.08 * sin(time * 1.6)
        c.draw_rect(Rect2(210, 258, 2, 2), Color(0.50, 0.78, 1.0, a))
