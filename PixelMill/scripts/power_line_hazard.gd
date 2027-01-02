extends RefCounted
# Artwork only. The game owns timing and the 24-pixel damage zone.
static func draw(c: CanvasItem, x: float, floor_y: float, phase: float, elapsed: float) -> void:
    var pole_x := x - 88.0
    var top := floor_y - 152.0
    var base := floor_y - 2.0
    # Weathered metal utility pole behind the fallen cable.
    c.draw_rect(Rect2(pole_x - 7, top, 14, base - top), Color("29333a"))
    c.draw_rect(Rect2(pole_x - 4, top + 4, 3, base - top - 6), Color("6b6a5e"))
    c.draw_line(Vector2(pole_x - 21, top + 15), Vector2(pole_x + 21, top + 15), Color("41494a"), 7)
    for side in [-1.0, 1.0]:
        c.draw_rect(Rect2(pole_x + side * 18 - 3, top + 5, 6, 9), Color("d3a873"))
        c.draw_line(Vector2(pole_x + side * 18, top + 5), Vector2(pole_x + side * 18, top - 8), Color("2c3c45"), 2)
    for h in [52.0, 101.0, 140.0]:
        c.draw_line(Vector2(pole_x - 5, top + h), Vector2(pole_x + 5, top + h + 11), Color("aa8c67", 0.55), 2)
    c.draw_rect(Rect2(pole_x - 10, base - 10, 20, 10), Color("525950"))
    # Cable is broken at the crossarm and rests at the actual hazard location.
    var cable := PackedVector2Array([
        Vector2(pole_x + 18, top + 14), Vector2(pole_x + 25, top + 62),
        Vector2(pole_x + 37, floor_y - 28), Vector2(pole_x + 58, floor_y - 9),
        Vector2(x - 20, floor_y - 4), Vector2(x - 6, floor_y - 5), Vector2(x, floor_y - 4)
    ])
    c.draw_polyline(cable, Color("111820"), 7)
    c.draw_polyline(cable, Color("6d7770"), 3)
    c.draw_line(Vector2(x - 9, floor_y - 5), Vector2(x + 4, floor_y - 5), Color("d19b65"), 4)
    c.draw_circle(Vector2(x + 3, floor_y - 5), 3, Color("e6c29a"))
    var active := phase > 0.7 and phase < 1.75
    var warning := phase > 0.45 and phase <= 0.7
    if warning:
        c.draw_arc(Vector2(x, floor_y - 5), 21, PI, TAU, 20, Color("eebd74", 0.7), 2)
    if active:
        c.draw_circle(Vector2(x, floor_y - 7), 24, Color(0.20, 0.70, 1.0, 0.13))
        for i in range(4):
            var shift := sin(elapsed * 17.0 + i * 2.3) * 5.0
            var end_x := x + (i - 1.5) * 9.0 + shift
            var bolt := PackedVector2Array([
                Vector2(x, floor_y - 6), Vector2(x + shift, floor_y - 14),
                Vector2(end_x - shift, floor_y - 20 - float(i % 2) * 6),
                Vector2(end_x, floor_y - 27 - float(i % 2) * 6)
            ])
            c.draw_polyline(bolt, Color("75d9ff", 0.85), 2)
            c.draw_circle(bolt[bolt.size() - 1], 1.5, Color("d9f9ff"))
