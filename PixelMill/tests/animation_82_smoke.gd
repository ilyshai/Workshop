extends SceneTree
const Bosses = preload("res://scripts/beast_bosses.gd")
func _initialize() -> void:
    var b = Bosses.new()
    b.howl_time = 0.5
    assert(b.animation_frame(0, 0.0) == 3)
    b.howl_time = 0.0; b.charge = 1.0
    assert(b.animation_frame(0, 0.0) == 2)
    b.reset(); b.grip = true
    assert(b.animation_frame(1, 0.0) == 3)
    b.reset(); assert(b.animation_frame(2, 0.4) == 2)
    b.grab_time = 0.3; assert(b.animation_frame(2, 0.0) == 3)
    b.reset(); b.land_time = 0.3; b.ground_time = 4.0
    assert(b.animation_frame(3, 0.0) == 2)
    b.land_time = 0.0; assert(b.animation_frame(3, 0.3) == 3)
    b.reset(); b.charge = 1.0; assert(b.animation_frame(4, 0.0) == 2)
    b.stunned = 1.0; assert(b.animation_frame(4, 0.0) == 3)
    print("PASS: boss action animation frames")
    quit()
