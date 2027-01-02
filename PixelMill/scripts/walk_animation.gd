extends RefCounted
## Six gait phases assembled from the existing upper and lower body poses.
## This changes only the drawing, not speed, collision or attack reach.
static func stance(step: float, horizontal_velocity: float, _elapsed: float, dashing: bool = false) -> Dictionary:
    var strength := clampf(absf(horizontal_velocity) / 260.0, 0.0, 1.0)
    # Keep the deliberately slower walking tempo introduced in 6.3.
    var cycle := step * (0.95 if dashing else 0.65)
    var phase := fposmod(cycle, 2.0)
    var frame := mini(5, int(phase * 3.0))
    var wave := sin(phase * PI)
    var upper := [0, 1, 1, 0, 2, 2]
    var lower := [1, 1, 0, 2, 2, 0]
    return {
        "frame": frame,
        "pose": upper[frame],
        "legs_pose": lower[frame],
        "hip_offset": -0.8 * cos(phase * PI) * strength,
        "bob": -absf(wave) * (2.2 + 1.8 * strength) * strength,
        "lean": clampf(horizontal_velocity / 260.0, -1.0, 1.0) * (0.075 if dashing else 0.045) + wave * 0.025,
        "stretch": absf(wave) * 0.018 * strength
    }
