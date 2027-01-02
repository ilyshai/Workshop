extends RefCounted
## Deterministic, bounded visual particles; no nodes or gameplay collision.
static func draw_layer(c: CanvasItem, zone: int, room: int, t: float, quality: int, intensity: float, camera: float, foreground: bool) -> void:
    if intensity <= 0.0: return
    var z := clampi(zone, 0, 4)
    var left := camera - 440.0
    var right := camera + 440.0
    if z in [0, 4]:
        var count: int = [5, 10, 18][clampi(quality, 0, 2)] if not foreground else [2, 3, 6][clampi(quality, 0, 2)]
        for i in range(count):
            var seed := i * 173 + room * 71 + (91 if foreground else 0)
            var speed := (150.0 if foreground else 75.0) + float(seed % 69)
            var cycle := fposmod(t * speed + float(seed * 11), 390.0)
            var x := fposmod(float(seed * 37) - t * (14.0 + seed % 9), 1020.0) - 30.0
            if x < left or x > right: continue
            var alpha := (0.10 if foreground else 0.16) * intensity * (0.65 + float(seed % 5) * 0.07)
            if cycle < 330.0:
                c.draw_line(Vector2(x, cycle), Vector2(x - 2.0, cycle + (11.0 if foreground else 6.0)), Color(0.63, 0.74, 0.82, alpha), 1.0)
            elif cycle < 345.0 and not foreground:
                var splash := (cycle - 330.0) * 0.23
                c.draw_line(Vector2(x - splash, 332), Vector2(x - splash - 2, 330), Color(0.66, 0.78, 0.82, alpha), 1.0)
                c.draw_line(Vector2(x + splash, 332), Vector2(x + splash + 2, 330), Color(0.66, 0.78, 0.82, alpha), 1.0)
        if not foreground:
            for i in range(2 if quality > 0 else 1):
                var x := fposmod(float(i * 383 + room * 31) + t * (2.0 + i), 1120.0) - 80.0
                if x + 150 < left or x > right: continue
                c.draw_rect(Rect2(x, 300 + i * 11, 150, 2), Color(0.57, 0.67, 0.69, 0.035 * intensity))
            for i in range(2 if quality > 0 else 1):
                var drip_x := float(180 + i * 270 + room % 3 * 18)
                if drip_x < left or drip_x > right: continue
                var y := 150.0 + fposmod(t * 26.0 + i * 41.0, 110.0)
                c.draw_rect(Rect2(drip_x, y, 1, 3), Color(0.65, 0.75, 0.79, 0.18 * intensity))
            for i in range(2 if quality > 0 else 1):
                var debris_x := fposmod(float(i * 307 + room * 83) + t * (8.0 + i * 2.0), 1020.0) - 30.0
                if debris_x >= left and debris_x <= right:
                    var hop := absf(sin(t * 1.7 + i * 2.3)) * 2.0
                    c.draw_line(Vector2(debris_x, 331 - hop), Vector2(debris_x + 3, 330 - hop), Color(0.62, 0.56, 0.46, 0.17 * intensity), 1.0)
    elif not foreground:
        var count: int = [3, 6, 10][clampi(quality, 0, 2)]
        for i in range(count):
            var x := fposmod(float(i * 173 + room * 41) + t * (4.0 + i % 3), 1000.0)
            if x < left or x > right: continue
            var y := 290.0 - fposmod(float(i * 61) + t * (7.0 + i % 4), 170.0)
            c.draw_rect(Rect2(roundf(x), roundf(y), 2, 2), Color(0.74, 0.62, 0.48, 0.12 * intensity))
        if z in [1, 2] and quality > 0:
            for i in range(2):
                var pipe_x := float(250 + i * 380 + room % 2 * 34)
                if pipe_x < left or pipe_x > right: continue
                var rise := fposmod(t * 10.0 + i * 28.0, 38.0)
                c.draw_circle(Vector2(pipe_x + sin(t + i) * 3.0, 220.0 - rise), 3.0 + rise * 0.07, Color(0.62, 0.67, 0.65, 0.07 * intensity * (1.0 - rise / 38.0)))
                var sway := sin(t * 0.7 + i * 1.9) * 2.0
                c.draw_polyline(PackedVector2Array([Vector2(pipe_x - 32, 83), Vector2(pipe_x + sway, 108), Vector2(pipe_x + 40, 83)]), Color(0.14, 0.18, 0.19, 0.32 * intensity), 2.0)
