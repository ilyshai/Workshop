extends RefCounted
const PALETTES := [
    [Color("343b3d"), Color("59605a"), Color("b8895d")],
    [Color("303638"), Color("596066"), Color("d78b52")],
    [Color("243c3d"), Color("49615c"), Color("70ada2")],
    [Color("202c3c"), Color("45536a"), Color("86adce")],
    [Color("3b3d35"), Color("626456"), Color("c29b70")]
]
static func draw(c: CanvasItem, zone: int, room: int) -> void:
    var index := clampi(zone, 0, 4)
    var colors: Array = PALETTES[index]
    var dark: Color = colors[0]
    var mid: Color = colors[1]
    var accent: Color = colors[2]
    # Surface always meets the gameplay floor at y=334.
    c.draw_rect(Rect2(0, 334, 960, 92), Color("172128"))
    if index == 3:
        # Broken rock and luminous mineral seams in the cave.
        for i in range(16):
            var x := i * 64.0 - 8.0
            var h := 4.0 + float((i * 17 + room * 7) % 9)
            c.draw_colored_polygon(PackedVector2Array([Vector2(x,334),Vector2(x+18,334-h),Vector2(x+42,334-h*0.5),Vector2(x+70,334),Vector2(x+64,385),Vector2(x-4,385)]), mid)
            c.draw_line(Vector2(x+18,338), Vector2(x+28,366), Color("192831"), 3)
            c.draw_line(Vector2(x+42,351), Vector2(x+49,365), Color(accent, 0.6), 2)
        c.draw_rect(Rect2(0, 385, 960, 41), dark)
    elif index == 0 or index == 4:
        # Weathered masonry, cracks and weeds for the outdoor yards.
        c.draw_rect(Rect2(0, 334, 960, 92), dark)
        for i in range(13):
            var x := i * 82.0 - 20.0
            c.draw_rect(Rect2(x, 334, 78, 16), mid)
            c.draw_line(Vector2(x+12, 339), Vector2(x+21, 347), Color("1d2929"), 2)
            c.draw_rect(Rect2(x+4, 355, 69, 27), Color(mid, 0.56))
            c.draw_line(Vector2(x+15, 335), Vector2(x+12, 326), Color("7a9167", 0.8), 2)
            c.draw_line(Vector2(x+15, 335), Vector2(x+21, 328), Color("7a9167", 0.8), 2)
    else:
        # Steel plates, vents and bolts in the factory and basement.
        c.draw_rect(Rect2(0, 334, 960, 92), dark)
        c.draw_rect(Rect2(0, 334, 960, 8), mid)
        for i in range(13):
            var x := i * 80.0
            c.draw_rect(Rect2(x+2, 346, 76, 31), Color(mid, 0.65))
            c.draw_rect(Rect2(x+2, 346, 76, 31), Color("151e25"), false, 2)
            for k in range(4):
                c.draw_line(Vector2(x+15+k*12, 354), Vector2(x+9+k*12, 369), Color("1c292d"), 3)
            c.draw_circle(Vector2(x+7, 350), 2, Color(accent, 0.65))
            c.draw_circle(Vector2(x+72, 372), 2, Color(accent, 0.65))
        c.draw_line(Vector2(0, 384), Vector2(960, 384), Color(accent, 0.3), 3)
    # Sparse, deterministic foreground details. They do not affect collision.
    for i in range(8):
        var x := float((i * 139 + room * 47) % 960)
        if index == 2:
            # Basement: shallow reflections and damp patches under the floor.
            c.draw_line(Vector2(x, 399), Vector2(x + 45, 399), Color("86d4cd", 0.25), 2)
            c.draw_line(Vector2(x + 8, 404), Vector2(x + 33, 404), Color("baded2", 0.18), 1)
        elif index == 3:
            c.draw_line(Vector2(x, 397), Vector2(x + 15, 409), Color(accent, 0.28), 2)
            c.draw_line(Vector2(x + 15, 409), Vector2(x + 31, 401), Color(accent, 0.22), 2)
        elif index == 0 or index == 4:
            c.draw_rect(Rect2(x, 388 + (i % 2) * 10, 16, 3), Color("b19b7c", 0.18))
        else:
            c.draw_rect(Rect2(x, 393, 22, 4), Color("d6a46b", 0.22))
    # Collision plane remains clear and level in every zone.
    c.draw_line(Vector2(0, 335), Vector2(960, 335), Color(accent, 0.8), 2)
