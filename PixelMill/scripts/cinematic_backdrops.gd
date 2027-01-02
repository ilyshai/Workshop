extends RefCounted
const TITLES := ["Заводской двор", "Сборочный цех", "Щитовая", "Тоннель", "Железнодорожный тупик"]
const ACCENTS := [Color("e6ae70"), Color("ff9b52"), Color("65c6b6"), Color("86a9ee"), Color("d99886")]
const ART: Texture2D = preload("res://art/approved_zones_53.png")
const LAB: Texture2D = preload("res://art/laboratory_52.png")

static func source_rect(zone: int, room: int) -> Rect2:
    var index := clampi(zone, 0, 4)
    var band_height := float(ART.get_height()) / 5.0
    var width := (band_height - 8.0) * 960.0 / 334.0
    var max_shift := maxf(0.0, float(ART.get_width()) - width)
    var shift := float(room % 10) / 9.0 * max_shift
    return Rect2(shift, index * band_height + 4.0, width, band_height - 8.0)

# Deterministic, room-specific silhouettes add distinct places without
# changing the collision map or moving with the player.
static func draw_room_details(c: CanvasItem, zone: int, room: int) -> void:
    var seed_value := (room * 109 + zone * 53 + 19) % 997
    var accent: Color = ACCENTS[clampi(zone, 0, 4)]
    for i in range(3):
        var x := 65.0 + float((seed_value * (i * 2 + 3) + i * 211) % 780)
        var y := 124.0 + float((seed_value * (i + 1) + i * 31) % 120)
        var w := 24.0 + float((seed_value + i * 13) % 35)
        match zone:
            0, 4:
                # Yard landmarks: gantry posts and distinctive signal panels.
                c.draw_line(Vector2(x, y - 55), Vector2(x, 330), Color("243239", 0.50), 5)
                c.draw_line(Vector2(x - w, y - 40), Vector2(x + w, y - 40), Color("243239", 0.50), 4)
                c.draw_rect(Rect2(x - 11, y - 30, 22, 16), Color("293940", 0.65))
                c.draw_circle(Vector2(x, y - 22), 3, Color(accent, 0.48))
            1:
                # Fixed pipes and vents, varied per workshop room.
                c.draw_line(Vector2(x, y - 80), Vector2(x, y + 30), Color("25343a", 0.55), 8)
                c.draw_line(Vector2(x, y + 30), Vector2(x + w, y + 30), Color("25343a", 0.55), 8)
                c.draw_rect(Rect2(x - 8, y - 25, 16, 23), Color("586266", 0.58))
                c.draw_line(Vector2(x - 5, y - 14), Vector2(x + 5, y - 14), Color(accent, 0.50), 2)
            2:
                # Lab control panels with different readouts.
                c.draw_rect(Rect2(x, y, w + 18, 30), Color("132b31", 0.68))
                c.draw_rect(Rect2(x + 3, y + 3, w + 12, 24), Color("356461", 0.57))
                for n in range(3):
                    var bar_width := 4.0 + float((seed_value + n * 7 + i * 3) % 13)
                    c.draw_rect(Rect2(x + 7, y + 7 + n * 6, bar_width, 2), Color(accent, 0.58))
            3:
                # Cave mineral silhouettes and old braces.
                c.draw_colored_polygon(PackedVector2Array([Vector2(x, y + 28), Vector2(x + w * 0.3, y - 15), Vector2(x + w * 0.7, y + 28)]), Color("344b61", 0.55))
                c.draw_line(Vector2(x + w * 0.3, y - 9), Vector2(x + w * 0.45, y + 19), Color(accent, 0.45), 2)
    # Small fixed lights provide a unique pattern for every room.
    for bit in range(7):
        var x := 35.0 + bit * 125.0
        var enabled := (room & (1 << bit)) != 0
        c.draw_rect(Rect2(x, 66, 5, 3), Color(accent, 0.5 if enabled else 0.1))

static func draw(c: CanvasItem, zone: int, room: int, time: float, _hero_x: float = 480.0) -> void:
    var index := clampi(zone, 0, 4)
    var crop := source_rect(zone, room)
    c.draw_texture_rect_region(ART, Rect2(0, 0, 960, 334), crop)
    c.draw_rect(Rect2(0, 0, 960, 334), Color(0.02, 0.03, 0.05, 0.18))
    draw_room_details(c, index, room)
    c.draw_rect(Rect2(0, 334, 960, 206), Color("14212b"))
    c.draw_line(Vector2(0, 334), Vector2(960, 334), Color(ACCENTS[index], 0.65), 2.0)
    c.draw_line(Vector2(0, 344), Vector2(960, 344), Color(0.63, 0.67, 0.66, 0.16), 1.0)
    for i in range(18):
        var x := fposmod(float(i * 83 + room * 31) + time * (2.0 + index), 960.0)
        var y := 75.0 + fposmod(float(i * 47 + room * 7) - time * 3.0, 250.0)
        c.draw_circle(Vector2(x, y), 0.9, Color(ACCENTS[index], 0.24))
