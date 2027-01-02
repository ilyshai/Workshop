extends RefCounted
## Horizontal camera in room-local coordinates; actor physics is untouched.
var look := 0.0
func reset() -> void: look = 0.0
func update(dt: float, camera: float, target: float, velocity: float, left_limit: float, right_limit: float) -> float:
    var look_target := clampf(velocity / 260.0, -1.0, 1.0) * 48.0
    look = lerpf(look, look_target, 1.0 - exp(-3.5 * maxf(0.0, dt)))
    var wanted := target + look
    var delta := wanted - camera
    var dead_zone := 24.0 * clampf(absf(velocity) / 70.0, 0.0, 1.0)
    var adjustment := signf(delta) * maxf(0.0, absf(delta) - dead_zone)
    var next := camera + adjustment * (1.0 - exp(-7.0 * maxf(0.0, dt)))
    return clampf(next, left_limit, right_limit)
