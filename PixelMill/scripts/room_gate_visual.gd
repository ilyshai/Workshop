extends RefCounted
const Mill=preload("res://scripts/mill.gd")
static var cache={}

static func gate(locked,zone):
    var m=Mill.new()
    m.rng.seed=83+zone
    m.canvas=Image.create(72,90,false,Image.FORMAT_RGBA8)
    var paint=["675053","6c4640","485554","454857","714637","664039"][zone]
    m.r(2,7,68,82,"181622")
    m.r(7,12,58,77,"292331")
    for j in 5:m.r(11+j*2,15+j,50-4*j,72-j,"191520")
    for x in [2,61]:
        m.plate(x,7,9,83,m.M,m.L)
        for y in range(14,86,13):
            m.r(x+3,y,3,3,m.D)
            m.r(x+3,y,2,1,m.L)
        m.plate(x-2,80,13,10,m.S,m.R)
    for side in 2:
        var w=25 if locked else 6
        var x=11 if side==0 else 61-w
        m.plate(x,12,w,77,paint,m.L)
        if locked:
            m.plate(x+3,19,19,15,m.S,m.H)
            for k in 4:
                m.r(x+5,21+k*3,14,2,"1b1924")
                m.r(x+5,21+k*3,14,1,m.M)
            m.plate(x+3,39,19,39,paint,m.M)
            for y in [35,79]:
                m.plate(x,y,25,5,m.M,m.L)
                for u in [3,20]:m.r(x+u,y+2,2,2,m.D)
            for i in 37:
                var u=x+m.n(1,21)
                var v=m.n(15,84)
                m.r(u,v,m.n(1,3),m.n(1,4),m.R)
                if i%3==0:m.r(u,v,2,1,m.H)
        for y in [17,44,72]:
            var u=8+51*side
            m.plate(u,y,5,9,m.R,m.H)
            m.r(u,y+4,5,1,m.D)
    if locked:
        m.plate(24,49,24,7,m.S,m.L)
        m.r(26,51,19,2,m.L)
        m.plate(33,53,7,8,m.R,"daac60")
        m.r(36,56,1,3,m.D)
    else:
        for i in 5:m.r(17+i*3,88-i*2,38-6*i,1,m.M)
    m.plate(0,4,72,10,m.M,m.L)
    for x in [4,9,58,63]:m.r(x,8,2,2,m.D)
    m.plate(24,0,24,11,m.S,m.H)
    m.r(28,3,15,4,"ce5235" if locked else "73b781")
    m.r(29,3,12,1,"ffad68" if locked else "c3e6af")
    m.r(1,87,70,3,m.D)
    m.r(2,88,68,1,m.L)
    return ImageTexture.create_from_image(m.canvas)

static func draw(c:CanvasItem,seam:float,floor_y:float,zone:int,locked:bool,_time:float,_variant:int=0):
    var key=zone*2+int(locked)
    if not cache.has(key):cache[key]=gate(locked,zone)
    c.draw_texture_rect(cache[key],Rect2(seam-57.6,floor_y-144,115.2,144),false)
