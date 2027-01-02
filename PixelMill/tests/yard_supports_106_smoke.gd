extends SceneTree
const FloorArt = preload("res://scripts/yard_floor_105.gd")
func _initialize() -> void:
    var platforms: Array[Rect2] = [Rect2(215,258,135,12), Rect2(415,218,125,12), Rect2(620,260,125,12)]
    var counts := [2, 1, 2]
    for style in range(3):
        var ledge := platforms[style]
        var parts := FloorArt.support_rects(ledge, 334.0, style)
        assert(parts.size() == counts[style])
        for r in parts:
            assert(is_equal_approx(r.position.y, ledge.position.y + 12.0))
            assert(is_equal_approx(r.end.y, 334.0))
            assert(r.position.x >= ledge.position.x and r.end.x <= ledge.end.x)
            assert(r.size.x > 0.0 and r.size.y > 0.0)
    print("PASS: three support styles overlap the deck, meet the floor, remain inside platform widths")
    quit()
