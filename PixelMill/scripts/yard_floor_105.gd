extends RefCounted
# Draw-only yard tiles: all positions are measured relative to existing surfaces.
const FLOOR_ATLAS: Texture2D = preload("res://art/yard_floor_tiles_105.png")
const PLATFORM_ATLAS: Texture2D = preload("res://art/yard_platform_parts_105.png")
const SUPPORT_ATLAS: Texture2D = preload("res://art/platform_supports_106.png")
const SUPPORT_RECTS := [Rect2(226,32,172,944), Rect2(573,33,391,943), Rect2(1142,34,172,942)]
const FLOOR_TOP := [Rect2(739,44,695,187), Rect2(739,275,695,190), Rect2(25,275,675,190)]
const UNDER := [Rect2(25,509,675,186), Rect2(739,509,695,185), Rect2(1473,509,674,185)]
const TOP_ORDER := [0,1,0,2,0,1]
const UNDER_ORDER := [2,0,1,2,1,0]
const PLATFORM := Rect2(19,150,988,175)
const BRACKET := Rect2(260,470,503,400)

static func draw_floor(c: CanvasItem) -> void:
    # The 334 line remains the playable surface. Draw tiles with a pixel of
    # overlap; existing ground behind their transparent edges fills any gaps.
    for i in range(6):
        var x := i * 160.0
        c.draw_texture_rect_region(FLOOR_ATLAS, Rect2(x, 334, 161, 44), FLOOR_TOP[TOP_ORDER[i]])
        c.draw_texture_rect_region(FLOOR_ATLAS, Rect2(x, 378, 161, 47), UNDER[UNDER_ORDER[i]])

# Separate rear pass keeps supports behind the checkpoint, hero and robots.
static func support_rects(ledge: Rect2, floor_y: float, style: int) -> Array[Rect2]:
    var variant := clampi(style, 0, 2)
    var src: Rect2 = SUPPORT_RECTS[variant]
    var top := ledge.position.y + 12.0
    var h := maxf(0.0, floor_y - top)
    var w := h * src.size.x / src.size.y
    var centers := [ledge.position.x + ledge.size.x * 0.25, ledge.position.x + ledge.size.x * 0.75]
    if variant == 1:
        centers = [ledge.get_center().x]
    var result: Array[Rect2] = []
    for center in centers:
        result.append(Rect2(roundf(center - w * 0.5), top, roundf(w), h))
    return result

static func draw_support(c: CanvasItem, ledge: Rect2, floor_y: float, style: int) -> void:
    var src: Rect2 = SUPPORT_RECTS[clampi(style, 0, 2)]
    for dest in support_rects(ledge, floor_y, style):
        c.draw_texture_rect_region(SUPPORT_ATLAS, dest, src, Color(0.78, 0.79, 0.83, 0.88))

static func draw_ledge(c: CanvasItem, ledge: Rect2, _floor_y: float) -> void:
    # Use the exact same x/y/width as the existing one-way collision rectangle.
    var x := ledge.position.x
    var y := ledge.position.y
    var w := ledge.size.x
    for offset in [7.0, w - 31.0]:
        c.draw_texture_rect_region(PLATFORM_ATLAS, Rect2(x + offset, y + 9, 24, 20), BRACKET, Color(0.72, 0.73, 0.78, 0.90))
    c.draw_texture_rect_region(PLATFORM_ATLAS, Rect2(x, y, w, 20), PLATFORM)
