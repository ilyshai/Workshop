extends RefCounted
# Each effect uses the same path for collision and rendering.
const NAMES = ["Буровой выпад","Зубчатый круг","Прыжок гончей","Жало","Ножницы","Лазерный прицел","Дуплет","Огненная струя","Разряд","Навесной залп","Откачка энергии","Магнитный импульс","Удар щитом","Таран","Рикошет","Сейсмический удар","Едкая лужа","Каток","Боевой клич","Стальной капкан"]
const DURATION=[.34,.52,.45,.36,.52,.22,.68,.67,.39,1.05,.48,.56,.27,.54,.88,.68,1.65,.83,.68,.6]
const COLORS=["ffb864","ffd580","ff704d","ffda58","ff5040","ff77e0","ffb94b","ff6b25","73deff","ff964b","8aff9f","ffe25d","ffcd8b","bef47a","ffc478","ff974a","8af06a","ffd8a1","ff6045","83ddff"]
var live:Array[Dictionary]=[]
func fire(id:int,x:float,d:float,hx:float):
    var count:=2 if id in [6,9,15,19] else 1
    for i in count:
        live.append({"id":id,"x":x,"d":d,"target":hx,"age":-i*(.18 if id in [6,9] else 0.0),"i":i,"hit":false})

# These tools are part of the chassis. The pose and hit region share one anchor.
const MOUNT={3:Vector2(-18,-5),4:Vector2(26,-15),0:Vector2(50,-34),1:Vector2(26,-31),2:Vector2(38,-41),12:Vector2(34,-46),13:Vector2(44,-20),17:Vector2(23,-23)}
const TRAVEL={3:113.,4:100.,0:64.,1:66.,2:82.,12:69.,13:99.,17:151.}
func pitch(e):
    return -1.32*e.d*sin(PI*clampf(e.age/DURATION[e.id],0,1)) if e.id==3 else 0.
func mounted_offset(e):
    var u=clampf(e.age/DURATION[e.id],0,1)
    var push=smoothstep(0,.47,u)-smoothstep(.54,1.,u)
    var clearance={0:20,1:30,2:23,3:55,4:21,12:22,13:23,17:32}[e.id]
    var reach=minf(TRAVEL[e.id],maxf(0,absf(e.target-e.x)-MOUNT[e.id].x-clearance))
    if e.id in [3,4]:
        var pivot=Vector2(0,-32)
        return Vector2(e.d*reach*push,43*push)+pivot-pivot.rotated(pitch(e))
    var rise= -44*sin(PI*u) if e.id==2 else 0.
    return Vector2(e.d*reach*push,rise)

func points(e:Dictionary)->Array:
    var k:int=e.id
    var u:=clampf(e.age/DURATION[k],0,1)
    var d:float=e.d
    var side:=1 if e.i==0 else -1
    var p:=Vector2(e.x,288)
    var dest:=Vector2(e.target,292)
    var start:=p+Vector2(d*28,0)
    var end:=start
    var r:=9.0
    var swing:=sin(PI*u)
    if k in MOUNT:
        var anchor=Vector2(e.x,264 if k in [3,4] else 334)+mounted_offset(e)
        end=anchor+(MOUNT[k]*Vector2(d,1)).rotated(pitch(e))
        start=end
        r={3:12.,4:16.,0:11.,1:22.,2:26.,12:15.,13:18.,17:24.}[k]
        if k==4:start.x=anchor.x
        if k==0:start.x-=30*d
        if k==12 or k==13:
            start.y+=25 if k==12 else 13
            end.y-=25 if k==12 else 13
        return [start,end,r]
    match k:
        5:
            start.y-=54;end=start.lerp(dest,1.16);r=5
        6:
            end=start+Vector2(d*420*u,-e.i*24);start=end-Vector2(d*15,0);r=6
        7:
            end=start+Vector2(d*148*minf(1,u*3),sin(10*u)*13);r=17
        8:
            end=start+Vector2(d*284,-14);r=8
        9:
            end=p.lerp(dest+Vector2(44*e.i*d,34),u)+Vector2(0,-158*sin(u*PI));start=end;r=30 if u>.91 else 10
        10:
            start.y-=52;end=dest;r=6
        11:
            start=p+Vector2(0,-38);end=start;r=132*u
        14:
            end=start+Vector2(d*151*swing,-31*sin(u*TAU));start=end;r=20
        15:
            end=Vector2(e.x+side*196*u,324);start=end;r=15
        16:
            start=Vector2(e.target,327);end=start;r=39*minf(1,u*4)
        18:
            start=p;end=p;r=131*u
        19:
            end=Vector2(e.target+side*90*(1-u),267);start=end+Vector2(0,62);r=10
    return [start,end,r]

func tick(g,delta:float):
    for e in live.duplicate():
        e.age+=delta
        if e.age<0: continue
        if e.age>DURATION[e.id]:
            live.erase(e)
            continue
        if e.hit: continue
        var geo=points(e)
        var a:Vector2=geo[0]
        var b:Vector2=geo[1]
        var center:Vector2=g.hero-Vector2(0,43)
        var dist:=center.distance_to(a)
        var ring:bool=e.id in [11,18]
        if ring: dist=absf(dist-geo[2])
        else:
            for y in [-26,0,26]:
                var pt:=center+Vector2(0,y)
                var nearest:Vector2=a if a==b else Geometry2D.get_closest_point_to_segment(pt,a,b)
                dist=minf(dist,pt.distance_to(nearest))
        if dist <= (15.0 if ring else geo[2]+12.0):
            e.hit=true
            var hp:int=g.health
            var rev:int=g.room_revision
            g.apply_damage(e.x)
            if rev!=g.room_revision or g.mode!="play":return
            if g.health<hp:
                if e.id==10: g.energy=maxf(0,g.energy-22)
                if e.id==11: g.vel.x=signf(e.x-g.hero.x)*310
                if e.id in [12,13,18]: g.vel.x=e.d*390

const FX=preload("res://scripts/strike.gd")
func draw(c):
    for e in live:
        if e.age<0:continue
        var geo=points(e)
        var a:Vector2=geo[0]
        var b:Vector2=geo[1]
        var r:float=geo[2]
        var k:int=e.id
        var u:float=e.age/DURATION[k]
        var d:float=e.d
        match k:
            0,1,2,3,4,12,13,17:
                if u>.32 and u<.73 and (e.hit or absf(b.x-c.hero.x)<r+14):
                    var contact=b if k==0 else (a+b)*.5+Vector2(d*r,0)
                    for i in 5:
                        var v=Vector2(d*cos(i*1.35),-absf(sin(i*1.35)))
                        var travel=fposmod(u*72+i*3,17)
                        c.draw_line(contact+v*travel,contact+v*(travel+4),Color("ffcd76"),1.8)
            14:
                FX.cel(c,k,u,b,Vector2.ONE*r*2.7,d)
            5,7,8,10:
                FX.span(c,k,u*(2 if k==7 else 1),a,b,[64,96,81,75][[5,7,8,10].find(k)])
            6:FX.cel(c,k,u*3,b,Vector2(64,58),d)
            9:
                c.draw_arc(Vector2(e.target+44*e.i*d,328),24,0,PI,12,Color(COLORS[k]),3)
                FX.cel(c,k,u*2,b,Vector2.ONE*(116 if u>.91 else 52),d)
            11,18:FX.cel(c,k,u,a,Vector2.ONE*r*2.21)
            19:FX.cel(c,k,u,(a+b)*.5,Vector2(86,58 if k==13 else 93),-1 if k==19 and e.i==0 else 1 if k==19 else d)
            15:FX.cel(c,k,u*2,b,Vector2(63,68),1 if e.i==0 else -1)
            16:FX.cel(c,k,u*3,b,Vector2(r*2.3,72))

func motion(id:int,x:float)->Vector2:
    for e in live:
        if e.id!=id or absf(e.x-x)>32 or e.age<0:continue
        var u:=clampf(e.age/DURATION[id],0,1)
        var s:=sin(PI*u)
        var d:float=e.d
        if id in MOUNT:return mounted_offset(e)
        match id:
            15:return Vector2(d*6*s,-12*maxf(0,1-u*5))
    return Vector2.ZERO
