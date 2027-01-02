extends RefCounted
## Draw from the game's _draw after Backdrops.draw, before actors.
## The shift is visual only: no collision, save data, or input changes.
const ACCENTS := [Color("e9b67b"), Color("ff9a5e"), Color("76cfb6"), Color("97b7f4"), Color("dba38c")]

static func draw(game: CanvasItem, zone: int, room: int, elapsed: float, hero_x: float) -> void:
    var z := clampi(zone, 0, 4)
    var color: Color = ACCENTS[z]
    # Structures remain fixed to the world; time-based lights remain animated.
    var far_shift := 0.0
    var near_shift := 0.0
    match z:
        0:
            # Factory yard: distant pennants and a moving searchlight.
            for i in range(6):
                var x := 65.0 + float(i) * 168.0 - far_shift
                game.draw_line(Vector2(x, 93), Vector2(x + 96, 109), Color(color, 0.15), 1)
                game.draw_colored_polygon(PackedVector2Array([Vector2(x + 28, 99), Vector2(x + 39, 101), Vector2(x + 34, 113)]), Color(color, 0.18))
            var beam_x := 440.0 + sin(elapsed * 0.13 + room) * 115.0 - far_shift
            game.draw_colored_polygon(PackedVector2Array([Vector2(beam_x, 146), Vector2(beam_x + 22, 146), Vector2(beam_x + 75, 320), Vector2(beam_x - 28, 320)]), Color(color, 0.025))
        1:
            # Workshop: alternating conveyor lights and a suspended cable.
            for i in range(8):
                var x := 58.0 + float(i) * 130.0 - far_shift
                game.draw_line(Vector2(x, 200), Vector2(x + 48, 200), Color("121d26", 0.35), 3)
                var pulse := 0.12 + 0.09 * maxf(0.0, sin(elapsed * 2.0 - i * 0.8))
                game.draw_rect(Rect2(x + 15, 193, 8, 4), Color(color, pulse))
            game.draw_line(Vector2(-10, 224), Vector2(970, 224), Color("19242c", 0.26), 4)
        2:
            # Laboratory: small scanning indicators on fixed consoles.
            for i in range(10):
                var x := fposmod(float(i) * 119.0 + float(room * 13), 970.0) - far_shift
                var y := 145.0 + float((i * 37 + room * 5) % 120)
                var brightness := 0.15 + maxf(0.0, sin(elapsed * 2.5 + i)) * 0.25
                game.draw_line(Vector2(x, y), Vector2(x + 5, y), Color(color, brightness), 1)
            for i in range(5):
                var x := 110.0 + i * 205.0 - near_shift
                game.draw_line(Vector2(x, 327), Vector2(x + 78, 327), Color(color, 0.16), 2)
        3:
            # Cave: distant little crystals shimmer, without touching gameplay.
            for i in range(12):
                var x := fposmod(65.0 + float(i) * 103.0 + float(room * 17), 960.0) - far_shift
                var y := 180.0 + float((i * 37 + room * 11) % 110)
                var pulse := 0.12 + 0.1 * absf(sin(elapsed * 1.2 + i))
                game.draw_colored_polygon(PackedVector2Array([Vector2(x, y - 8), Vector2(x + 4, y), Vector2(x, y + 6), Vector2(x - 4, y)]), Color(color, pulse))
        4:
            # Rear yard: embers drift in the light and grass grows by the fence.
            for i in range(12):
                var x := fposmod(float(i) * 89.0 + elapsed * 4.0, 980.0) - far_shift
                var y := 300.0 - fposmod(float(i) * 37.0 + elapsed * 10.0, 145.0)
                game.draw_rect(Rect2(x, y, 2, 2), Color(color, 0.28))
    if z in [0, 4]:
        for i in range(12):
            var x := 28.0 + float(i) * 87.0 - near_shift
            var sway := sin(elapsed * 1.1 + i * 0.8) * 2.0
            game.draw_line(Vector2(x, 333), Vector2(x - 5 + sway, 321 - i % 3 * 3), Color("63806b", 0.25), 2)
            game.draw_line(Vector2(x, 333), Vector2(x + 6 + sway, 324), Color("63806b", 0.2), 2)
        # Thin atmospheric bands remain behind the actors and platforms.
        for i in range(4):
            var fog_x := fposmod(float(i) * 280.0 + elapsed * (3.0 + i), 1200.0) - 120.0
            game.draw_rect(Rect2(fog_x, 300 + i * 7, 105, 2), Color(0.58, 0.68, 0.72, 0.045))
    # Shallow floor plates below the collision line. No moving gameplay geometry.
    for i in range(12):
        var x := fposmod(float(i) * 98.0 - near_shift + 100.0, 1176.0) - 100.0
        game.draw_line(Vector2(x, 347), Vector2(x + 86, 347), Color(color, 0.10), 1)
        game.draw_line(Vector2(x + 22, 350), Vector2(x + 13, 388), Color(color, 0.07), 1)
        game.draw_circle(Vector2(x + 11, 352), 1.5, Color(color, 0.16))
