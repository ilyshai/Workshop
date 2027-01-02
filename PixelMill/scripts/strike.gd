extends RefCounted
const sheet=preload("res://art/attacks.png")
static func cel(g,k,phase,p,size,d=1,angle=0.0):
    var frame=posmod(floori(phase*12),12)
    var local=Transform2D(angle,Vector2(-1 if d<0 else 1,1),0,p.round())
    g.draw_set_transform_matrix(g.world_draw_transform*local)
    g.draw_texture_rect_region(sheet,Rect2(-size*.5,size),Rect2(80*frame,80*k,80,80))
    g.draw_set_transform_matrix(g.world_draw_transform)
static func span(g,k,phase,a,b,h):
    var v=b-a
    cel(g,k,phase,(a+b)*.5,Vector2(maxf(3,v.length()),h),signf(v.x),v.angle() if v.x>=0 else (-v).angle())
