extends SceneTree
func _initialize():
    var arsenal=preload("res://scripts/arsenal.gd").new()
    for k in arsenal.MOUNT:
        for d in [-1,1]:
            arsenal.live.clear()
            arsenal.fire(k,480,d,480+100*d)
            var e=arsenal.live[0]
            for i in 61:
                e.age=i/60.*arsenal.DURATION[k]
                var off=arsenal.mounted_offset(e)
                var anchor=Vector2(480,264 if k in [3,4] else 334)+off
                var tool=anchor+(arsenal.MOUNT[k]*Vector2(d,1)).rotated(arsenal.pitch(e))
                var points=arsenal.points(e)
                assert(Geometry2D.get_closest_point_to_segment(tool,points[0],points[1]).distance_to(tool)<.01)
                if i==0 or i==60:assert(off.length()<.001)
    var tex=load("res://art/loadouts.png").get_image()
    for row in 5:
        for i in 20:
            var bounds=tex.get_region(Rect2i(i*112,row*96,112,96)).get_used_rect()
            assert(bounds.size.y>35 and bounds.end.x<112 and bounds.end.y<96)
    print("PASS 976 mounted poses, 100 hero poses")
    quit()
