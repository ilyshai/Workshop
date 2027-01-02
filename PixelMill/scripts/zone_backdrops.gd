extends RefCounted
# Layered vector scenery: all geometry stays behind the playable plane at y=334.
const TITLES := ["Заводской двор", "Сборочный цех", "Щитовая", "Тоннель", "Железнодорожный тупик"]
const ACCENTS := [Color("e6ae70"), Color("ff9b52"), Color("65c6b6"), Color("86a9ee"), Color("d99886")]

static func rect(c: CanvasItem, x: float, y: float, w: float, h: float, color: Color) -> void:
    c.draw_rect(Rect2(x, y, w, h), color)

static func line(c: CanvasItem, a: Vector2, b: Vector2, color: Color, width: float = 1.0) -> void:
    c.draw_line(a, b, color, width, true)

static func poly(c: CanvasItem, points: Array, color: Color) -> void:
    c.draw_colored_polygon(PackedVector2Array(points), color)

static func glow(c: CanvasItem, pos: Vector2, radius: float, color: Color) -> void:
    for i in range(8, 0, -1):
        c.draw_circle(pos, radius * float(i) / 8.0, Color(color, 0.012 + float(8 - i) * 0.006))

static func ellipse(c: CanvasItem, bounds: Rect2, color: Color) -> void:
    var points := PackedVector2Array()
    for i in range(32):
        var angle := float(i) * TAU / 32.0
        points.append(bounds.get_center() + Vector2(cos(angle), sin(angle)) * bounds.size * 0.5)
    c.draw_colored_polygon(points, color)

static func gradient(c: CanvasItem, top: Color, bottom: Color) -> void:
    for y in range(0, 540, 4):
        rect(c, 0, y, 960, 4, top.lerp(bottom, float(y) / 540.0))

static func window(c: CanvasItem, x: float, y: float, lit: bool, accent: Color) -> void:
    rect(c, x - 2, y - 2, 22, 33, Color("101e29"))
    rect(c, x, y, 18, 29, Color(accent, 0.6) if lit else Color("293d48"))
    line(c, Vector2(x + 9, y), Vector2(x + 9, y + 29), Color("16242d"), 2)
    line(c, Vector2(x, y + 14), Vector2(x + 18, y + 14), Color("16242d"), 2)

static func factory(c: CanvasItem, x: float, y: float, w: float, room: int, accent: Color) -> void:
    rect(c, x, y, w, 334 - y, Color("263b47"))
    poly(c, [Vector2(x - 8, y), Vector2(x + w * 0.5, y - 32), Vector2(x + w + 8, y)], Color("1a2c38"))
    for row in range(3):
        for col in range(int(w / 38.0)):
            window(c, x + 13 + col * 38, y + 17 + row * 48, (col + row + room) % 4 == 0, accent)
    for by in range(int(y) + 5, 332, 16):
        line(c, Vector2(x, by), Vector2(x + w, by), Color(0.5, 0.65, 0.7, 0.055))
    rect(c, x + w - 11, y, 6, 334 - y, Color("182b36"))

static func draw(c: CanvasItem, zone: int, room: int, time: float) -> void:
    var accent: Color = ACCENTS[zone]
    var variation := float(room % 10)
    if zone == 0 or zone == 4:
        var rear := zone == 4
        gradient(c, Color("1c253e") if rear else Color("192f47"), Color("b57f79") if rear else Color("a4aaa0"))
        var moon := Vector2(775 - variation * 9, 94)
        glow(c, moon, 100, Color("edc7a1"))
        c.draw_circle(moon, 26, Color("e7c9ab"))
        for i in range(9):
            var cx := fposmod(i * 153.0 + time * 2.0, 1190.0) - 130
            ellipse(c, Rect2(cx, 55 + (i % 3) * 24, 190, 18), Color(0.12, 0.19, 0.26, 0.17))
        # Distant industrial skyline and slow chimney smoke.
        for i in range(14):
            var bx := float(i) * 76 - 15
            var bh := 55.0 + float((i * 37 + room * 7) % 75)
            rect(c, bx, 260 - bh, 63, bh + 74, Color("344652") if rear else Color("425965"))
            if i % 3 == 0:
                rect(c, bx + 16, 106 - bh * 0.3, 12, 160, Color("354754"))
                for s in range(5):
                    var rise := fposmod(time * 7 + s * 23, 120)
                    c.draw_circle(Vector2(bx + 22 + rise * 0.23, 108 - bh * 0.3 - rise), 9 + rise * 0.12, Color(0.49, 0.51, 0.55, (1 - rise / 120) * 0.14))
        factory(c, -35, 168, 260, room, accent)
        factory(c, 610, 145 if rear else 175, 390, room + 1, accent)
        # Gate / rear loading bay, with a crane framed against the sky.
        rect(c, 300, 258, 255, 76, Color("20333d"))
        for i in range(14):
            line(c, Vector2(305 + i * 19, 263), Vector2(305 + i * 19, 334), Color("50616a"), 2)
        line(c, Vector2(293, 255), Vector2(560, 255), accent.darkened(0.45), 5)
        line(c, Vector2(496, 82), Vector2(496, 260), Color("263a46"), 7)
        line(c, Vector2(403, 99), Vector2(650, 99), Color("263a46"), 7)
        line(c, Vector2(496, 84), Vector2(415, 99), Color("263a46"), 3)
        line(c, Vector2(623, 102), Vector2(623, 184), Color("344652"), 2)
        if rear:
            for i in range(3):
                rect(c, 50 + i * 75, 287 - i * 7, 65, 47 + i * 7, Color("38424a"))
                for slat in range(4):
                    line(c, Vector2(53 + i * 75, 294 + slat * 10 - i * 7), Vector2(112 + i * 75, 294 + slat * 10 - i * 7), Color("68706b"), 1)
            for i in range(7):
                var px := 590.0 + i * 47
                line(c, Vector2(px, 334), Vector2(px + 12, 309 - i % 3 * 8), Color("4e6157"), 3)
        # Overhead wire and lamps.
        for i in range(24):
            var x := float(i) * 40
            line(c, Vector2(x, 72 + sin(x / 960 * PI) * 30), Vector2(x + 40, 72 + sin((x + 40) / 960 * PI) * 30), Color("172b38"), 2)
        for x in [245.0, 580.0]:
            line(c, Vector2(x, 217), Vector2(x, 334), Color("142630"), 5)
            line(c, Vector2(x, 217), Vector2(x + 33, 217), Color("142630"), 4)
            glow(c, Vector2(x + 31, 225), 48, accent)
            rect(c, x + 20, 216, 25, 6, accent)
    elif zone == 1:
        gradient(c, Color("121e2e"), Color("624737"))
        # Clerestory, repeated steel trusses and distant production line.
        for i in range(9):
            var x := float(i) * 120 - 30
            poly(c, [Vector2(x, 112), Vector2(x + 80, 47), Vector2(x + 80, 112)], Color("40566b"))
            line(c, Vector2(x, 112), Vector2(x + 80, 47), Color("152635"), 6)
            rect(c, x + 2, 151, 99, 165, Color("29343c"))
            for j in range(5):
                rect(c, x + 10, 163 + j * 28, 78, 2, Color("47505a"))
        for i in range(4):
            var x := 65.0 + i * 280
            rect(c, x, 0, 18, 334, Color("192731"))
            line(c, Vector2(x + 5, 0), Vector2(x + 5, 334), Color("576063"), 2)
            line(c, Vector2(x, 116), Vector2(x + 210, 32), Color("263640"), 10)
        rect(c, 0, 120, 960, 12, Color("172731"))
        for i in range(5):
            var x := 100.0 + i * 185
            line(c, Vector2(x, 125), Vector2(x, 176), Color("101e29"), 3)
            poly(c, [Vector2(x - 20, 186), Vector2(x - 8, 174), Vector2(x + 8, 174), Vector2(x + 20, 186)], Color("52616a"))
            glow(c, Vector2(x, 193), 65, accent)
            poly(c, [Vector2(x - 12, 187), Vector2(x + 12, 187), Vector2(x + 58, 330), Vector2(x - 58, 330)], Color(1, 0.69, 0.37, 0.04))
        for i in range(3):
            var x := 160.0 + i * 310
            rect(c, x, 257, 98, 77, Color("17242a"))
            rect(c, x + 9, 271, 80, 44, Color("ba6334"))
            glow(c, Vector2(x + 49, 292), 68, Color("ff8643"))
            for j in range(7):
                rect(c, x + 13 + j * 11, 268, 4, 50, Color("302a29"))
    elif zone == 2:
        gradient(c, Color("111f29"), Color("243e40"))
        # Brick vaults recede into dark flooded recesses.
        for row in range(12):
            for col in range(18):
                rect(c, col * 60 - (row % 2) * 30, row * 28, 58, 26, Color("26383b").lightened(float((col * 3 + row + room) % 5) * 0.012))
        for i in range(4):
            var x := 70.0 + i * 265
            rect(c, x, 140, 120, 194, Color("0d2029"))
            c.draw_arc(Vector2(x + 60, 140), 64, PI, TAU, 32, Color("40524f"), 15, true)
            rect(c, x - 10, 140, 14, 194, Color("354744"))
            rect(c, x + 116, 140, 14, 194, Color("354744"))
            for bar in range(5):
                line(c, Vector2(x + 12 + bar * 24, 140), Vector2(x + 12 + bar * 24, 334), Color("213b3f"), 3)
        for y in [48.0, 80.0]:
            line(c, Vector2(0, y), Vector2(960, y), Color("142b32"), 18)
            line(c, Vector2(0, y - 5), Vector2(960, y - 5), Color("577371"), 3)
            for x in range(15, 960, 130):
                rect(c, x, y - 12, 7, 24, Color("71817a"))
        for i in range(4):
            var x := 90.0 + i * 250
            glow(c, Vector2(x, 122), 60, accent)
            rect(c, x - 13, 116, 26, 7, accent)
            var drop := fposmod(time * 50 + i * 79, 197)
            line(c, Vector2(x + 42, 90 + drop), Vector2(x + 42, 95 + drop), Color(0.5, 0.79, 0.76, 0.5), 1)
        for i in range(12):
            ellipse(c, Rect2(i * 88, 340 + (i % 3) * 14, 77, 5), Color(0.3, 0.6, 0.55, 0.15))
    else:
        gradient(c, Color("10182c"), Color("35465d"))
        # Three layers of fractured limestone, stalactites and mineral seams.
        for layer in range(3):
            var color: Color = [Color("30425a"), Color("23334c"), Color("17263a")][layer]
            for i in range(12):
                var x := float(i) * 94 - 30 + layer * 19
                var depth := float((i * 43 + layer * 37 + room * 11) % 115)
                poly(c, [Vector2(x, 0), Vector2(x + 105, 0), Vector2(x + 70, 62 + depth + layer * 15), Vector2(x + 39, 24 + depth)], color)
                if i % 2 == 0:
                    poly(c, [Vector2(x - 30, 334), Vector2(x + 30, 236 + depth * 0.4), Vector2(x + 100, 334)], color)
        glow(c, Vector2(485, 187), 160, Color("779ee3"))
        for i in range(8):
            var x := 40.0 + i * 131
            var y := 290.0 + float((i * 17 + room) % 30)
            var h := 22.0 + float((i * 7 + room) % 30)
            glow(c, Vector2(x, y - h * 0.5), 40, accent)
            poly(c, [Vector2(x - 12, y), Vector2(x - 6, y - h * 0.8), Vector2(x + 2, y - h), Vector2(x + 12, y - h * 0.65), Vector2(x + 10, y)], Color("7299ba"))
            poly(c, [Vector2(x + 2, y - h), Vector2(x + 12, y - h * 0.65), Vector2(x + 10, y), Vector2(x + 1, y)], Color("3b6388"))
        for i in range(17):
            var x := fposmod(i * 71.0 + sin(time * 0.2 + i) * 14, 960)
            var y := 90 + fposmod(i * 47.0 - time * 5, 232)
            c.draw_circle(Vector2(x, y), 1.3, Color(0.64, 0.81, 1, 0.2 + sin(time + i) * 0.12))
    # Continuous walkable ledge and dark lower depth for touch-control readability.
    rect(c, 0, 334, 960, 206, Color("13212c") if zone != 3 else Color("182536"))
    line(c, Vector2(0, 334), Vector2(960, 334), accent.darkened(0.25), 3)
    line(c, Vector2(0, 343), Vector2(960, 343), Color(0.45, 0.55, 0.6, 0.22), 1)
    for i in range(21):
        var x := float(i) * 49 + float(room % 3) * 5
        line(c, Vector2(x, 347), Vector2(x - 22, 425), Color(0.5, 0.59, 0.65, 0.07), 1)
    for i in range(22):
        var x := fposmod(i * 47.0 + time * (3 + zone), 960)
        var y := 150 + fposmod(i * 71.0 - time * 3, 180)
        c.draw_circle(Vector2(x, y), 0.8, Color(accent, 0.12))
