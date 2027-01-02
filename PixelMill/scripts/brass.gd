extends RefCounted
const HERO = preload("res://art/hero_brass.png")
const ROBOTS = preload("res://art/robots_brass.png")
# Bounds in atlas pixels, followed by the horizontal pivot of the torso.
const POSES = [
 [50,34,306,295,178],[380,34,620,295,490],[690,35,920,295,807],[1014,36,1265,295,1122],[1320,18,1580,258,1452],
 [30,346,280,607,158],[366,370,590,607,474],[648,328,894,607,775],[947,375,1300,607,1058],[1336,370,1576,607,1440],
 [20,700,322,941,119],[325,640,633,941,427],[636,696,900,941,719],[933,692,1306,941,1022],[1307,716,1602,941,1450]]
const BOUNDS = [
 [39,54,292,258],[302,62,555,258],[574,76,837,257],[856,56,1100,257],[1126,70,1380,257],
 [24,302,298,526],[303,316,551,526],[574,311,841,526],[851,302,1102,526],[1122,313,1372,526],
 [22,590,274,775],[289,575,551,785],[569,578,796,786],[831,587,1105,786],[1131,580,1378,786],
 [27,838,278,1064],[297,842,550,1064],[555,844,835,1064],[859,819,1068,1064],[1106,834,1368,1064]]
const HEIGHT = [88,78,76,66,64,70,86,88,84,76,60,62,94,78,92,98,78,78,98,96]

static func region(r: Array) -> Rect2:
    return Rect2(r[0],r[1],r[2]-r[0],r[3]-r[1])

const LOADOUTS=preload("res://art/loadouts.png")
static func hero(c:CanvasItem, pose:int, weapon:int, tint:=Color.WHITE, progress:=0.0):
    var row:int={-1:0,0:1,1:2,2:3,4:4}.get(weapon,0)
    var frame=7 if pose==14 else 8+clampi(int(progress*12),0,11) if pose in [7,8,9] else clampi(pose,0,6)
    c.draw_texture_rect_region(LOADOUTS,Rect2(-60.8,-144,179.2,153.6),Rect2(112*frame,96*row,112,96),tint)

static func robot(c:CanvasItem,id:int,pose:int,tint:Color):
    var src := region(BOUNDS[id])
    var h:float = HEIGHT[id]
    var w := 2.0*roundf(h*src.size.x/src.size.y*.5)
    var dst := Rect2(-w*.5,-h,w,h)
    if id in [3,4,5,9,10,11,13,16,17]:
        c.draw_texture_rect_region(ROBOTS,dst,src,tint)
        return
    # Keep feet planted during anticipation. Lift alternating feet during locomotion.
    var foot := 12.0
    var offset := 2.0 if pose == 2 else -1.0 if pose == 3 else 0.0
    var crop := src.size.y*foot/h
    c.draw_texture_rect_region(ROBOTS,Rect2(dst.position.x,-h+offset,w,h-foot-offset),Rect2(src.position,Vector2(src.size.x,src.size.y-crop)),tint)
    for i in 2:
        var lift := 2.0 if pose==i else 0.0
        c.draw_texture_rect_region(ROBOTS,Rect2(dst.position.x+w*i*.5,-foot,w*.5,foot-lift),Rect2(src.position.x+src.size.x*i*.5,src.end.y-crop,src.size.x*.5,crop),tint)

# Local coordinates measured from the machine's centreline and ground.
static func panel(c,id:int,charge:float,hit:float,alpha:float):
    var panels={0:Vector2(12,-52),1:Vector2(1,-49),4:Vector2(0,-17),6:Vector2(13,-58),7:Vector2(3,-56),10:Vector2(0,-13),12:Vector2(4,-69),14:Vector2(-1,-63),15:Vector2(2,-65),18:Vector2(3,-63),19:Vector2(4,-69)}
    if not panels.has(id):return
    var p:Vector2=panels[id]
    var w:=16 if id in [4,10] else 20
    c.draw_rect(Rect2(p-Vector2(w*.5,5),Vector2(w,10)),Color("211d27",alpha))
    c.draw_line(p-Vector2(w*.5,5),p+Vector2(w*.5,-5),Color("b38a72",alpha),2)
    if id in [0,1,6,7,15]:
        for j in [-6,-2,2,6]:
            c.draw_line(p+Vector2(j,-3),p+Vector2(j-1,3),Color("8b6d64",alpha),2)
    else:
        var col:=Color("8aeef2" if id in [4,19] else "87ee86" if id==10 else "ffab46",alpha)
        c.draw_rect(Rect2(p-Vector2(5,2),Vector2(4+6*charge,4)),col)
        if hit>0:c.draw_circle(p,4,Color("fff3bb",alpha))

const TITANS=preload("res://art/titans.png")
const ANIM=[
 [[0,77,320,301],[5,411,319,594],[0,716,319,918]],
 [[333,40,652,301],[327,363,650,594],[323,670,656,918]],
 [[675,30,930,301],[669,349,925,594],[657,666,946,918]],
 [[934,14,1278,301],[938,344,1309,594],[974,640,1308,918]],
 [[1320,0,1610,301],[1316,335,1619,594],[1309,640,1619,918]]]
static func titan(c,id:int,tint:Color):
    var beast=c.beast_bosses
    var prep:bool=c.boss_telegraph>0 or beast.dive_warning>0 or (beast.primary>0 and beast.primary<.55)
    var release:bool=c.boss_attack_fx>0 or beast.charge>0 or beast.grip or beast.grab_time>0 or beast.land_time>0
    var pose:=2 if release else 1 if prep else 0
    var src:=region(ANIM[id][pose])
    var scale:float=[.63,.595,.61,.58,.57][id]
    var size:Vector2=(src.size*scale).round()
    c.draw_texture_rect_region(TITANS,Rect2(Vector2(-roundf(size.x*.5),-size.y),size),src,tint)
