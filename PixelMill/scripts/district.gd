extends RefCounted
const Mill=preload("res://scripts/mill.gd")
static var scenes={}
const AMBIENT=["f7e5d6","f5dabe","c6decc","a4c1df","ffc89a","ffcea5"]
const SOURCE=[.78,.44,.28,.76,.44,.35]

static func index(g)->int:
    return 5 if g.room==49 else g.sector_index()

static func light(g,x:float)->Color:
    var z=index(g)
    var sx:float=(g.world_draw_transform*Vector2(x,334)).x/960
    var intensity:=1.0-smoothstep(.04,.44,absf(sx-SOURCE[z]))
    return Color(AMBIENT[z]).lerp(Color.WHITE,.16+.28*intensity)

static func contact(g,p:Vector2,w:float,alpha:=1.0,platform:=false):
    var ground:float=g.FLOOR
    if platform:
        for ledge in g.platforms:
            if p.x>=ledge.position.x and p.x<=ledge.end.x and ledge.position.y>=p.y-3:
                ground=minf(ground,ledge.position.y)
    var height:=maxf(0,ground-p.y)
    var fade:=alpha*clampf(1-height/210,.18,1)
    var base:=Vector2(p.x,ground+1)
    var dir:=clampf(((g.world_draw_transform*base).x/960-SOURCE[index(g)])*2,-1,1)
    for i in 4:
        g.draw_ellipse_custom(base+Vector2(dir*(height*.19+2*i),i*.6),Vector2(w*(.68+.17*i),2.3+i*1.35),Color(.035,.032,.055,fade*(.36-.07*i)))

static func draw(g,world:Transform2D):
    var z=index(g)
    if not scenes.has(z):scenes[z]=Mill.new().build(z)
    var pan:=clampf(g.camera_x-480,-110,110)
    var x:=roundf(-60-pan*.08+((g.room*29)%49)-24)*2
    g.draw_set_transform(Vector2.ZERO)
    g.draw_texture_rect_region(scenes[z],Rect2(x,0,1200,368),Rect2(0,0,600,184))
    for i in 86:
        var left:=x-2*roundf(pan*i*.0025)
        g.draw_texture_rect_region(scenes[z],Rect2(left,368+i*2,1200,2),Rect2(0,184+i,600,1))
    for j in 35:
        var mote:=Vector2(fposmod(j*123.7+g.elapsed*5-pan*.4,960),375-fposmod(j*57+g.elapsed*(4+j%5),365)).round()
        g.draw_rect(Rect2(mote,Vector2(2,2)),Color(1,.9,.72,.16+.1*sin(g.elapsed+j)))
    g.draw_set_transform_matrix(world)
