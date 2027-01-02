extends SceneTree
var hero:=Vector2.ZERO
var vel:=Vector2.ZERO
var health:=100
var energy:=100.0
var mode:="play"
var room_revision:=0
func apply_damage(_x):health-=1
func _initialize():
    var a=preload("res://scripts/arsenal.gd").new()
    for k in 20:
        for d in [-1,1]:
            for miss in [false,true]:
                health=100
                hero=Vector2(480+80*d,334)
                a.fire(k,480,d,hero.x)
                if miss:hero.x=480-405*d
                for j in 145:a.tick(self,1.0/60)
                if (health==100)!=miss or a.live.size()>0:
                    print("FAIL ",k," ",d," ",miss)
                    quit(1)
                    return
    print("PASS 80 attack cases")
    quit()
