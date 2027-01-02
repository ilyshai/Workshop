extends SceneTree
const Yard = preload("res://scripts/yard_backdrop_104.gd")
func _initialize() -> void:
    var sources := [[Yard.SKY,0.08,0.30,334.0],[Yard.FAR,0.23,1.0,334.0],[Yard.MID,0.48,0.15,234.0],[Yard.NEAR,0.76,0.0,290.0]]
    var movements: Array[float] = []
    for config in sources:
        var texture: Texture2D = config[0]
        var first: Rect2 = Yard.source_for(texture, 400.0, config[1], config[2], 0.0, config[3])
        var last: Rect2 = Yard.source_for(texture, 560.0, config[1], config[2], 0.0, config[3])
        movements.append((first.position.x - last.position.x) / first.size.x)
        for cam in [-960.0, 0.0, 384.0, 480.0, 576.0, 960.0, 1920.0]:
            for wind in [-12.0, 0.0, 12.0]:
                var r: Rect2 = Yard.source_for(texture, cam, config[1], config[2], wind, config[3])
                if r.position.x < 0 or r.position.y < 0 or r.end.x > texture.get_width() or r.end.y > texture.get_height(): print("BAD ", texture.resource_path, " ", cam, " ", wind, " ", r, " texture=",texture.get_size())
                assert(r.position.x >= 0 and r.position.y >= 0)
                assert(r.end.x <= texture.get_width() and r.end.y <= texture.get_height())
    assert(movements[0] > movements[1] and movements[1] > movements[2] and movements[2] > movements[3])
    print("PASS: four independent parallax rates and bounded crops at both camera edges")
    quit()
