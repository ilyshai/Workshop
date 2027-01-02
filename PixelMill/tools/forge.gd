extends SceneTree
# Bake transparent 80 px attack cels. Rows 0–19 machines, 20–30 beasts, 31–35 weapons.
var sheet=Image.create(960,2880,false,Image.FORMAT_RGBA8)
var offset:Vector2i
var f:int
var t:float
var a:float
var ink="21192b"
var iron="665264"
var rim="e1b58a"
var white="fff9ce"
var c:String
const COLORS=["ffb864","ffd580","ff704d","ffda58","ff5040","ff77e0","ffb94b","ff6b25","73deff","ff964b","8aff9f","ffe25d","ffcd8b","bef47a","ffc478","ff974a","8af06a","ffd8a1","ff6045","83ddff","ff7240","ffa040","ffae76","ffc574","d89a64","ff7054","ff9967","71dfff","75d9ff","a0f4ff","baff63","f7b76c","86f3ff","ff9945","85eeff","b38cff"]
func box(x,y,w,h,col):
    var rect=Rect2i(int(x)+40,int(y)+40,int(w),int(h)).intersection(Rect2i(0,0,80,80))
    if rect.has_area():
        rect.position+=offset
        sheet.fill_rect(rect,Color(col))
func bar(x,y,u,v,col,w=1):
    var n=maxi(1,ceili(max(abs(x-u),abs(y-v))))
    for i in n+1:
        var p=Vector2(x,y).lerp(Vector2(u,v),float(i)/n).round()
        box(p.x-w/2,p.y-w/2,w,w,col)
func ball(x,y,r,col):
    var rad=int(r)
    for j in range(-rad,rad+1):
        var w=floori(sqrt(rad*rad-j*j))
        box(x-w,y+j,2*w+1,1,col)
func ray(angle,r,s,col,w=1,x=0,y=0):
    var v=Vector2.from_angle(angle)
    bar(x+v.x*r,y+v.y*r,x+v.x*s,y+v.y*s,col,w)
func arc(x,y,r,b,e,col,w=1):
    var n=ceili(abs(e-b)*r*1.6)+1
    for i in n:
        var p=Vector2.from_angle(lerpf(b,e,float(i)/n))*r
        box(x+p.x-w/2,y+p.y-w/2,w,w,col)
func glint(x,y,r):
    ray(0,-r,r,c,2,x,y)
    ray(PI/2,-r,r,c,2,x,y)
    ball(x,y,r*.45,white)
func sparks(x,y,spread,num=8):
    for i in num:
        var q=(f*3+i*11)%spread
        ray(i*2.4,q,q+3,c if i%2 else white,1,x,y)
func blade(x,y,k):
    for i in 3:
        var q=-1.24+t*1.6-i*.2
        arc(x-i*6,y,29,q-1.6,q+1.3,c,4)
        arc(x-i*6,y,30,q-1.3,q+1.3,white,2)
        if k:arc(x-i*6,y,26,q-.7,q+.7,ink,1)
func cel(k):
    var s=sin(PI*t)
    if k in [3,4,21,34]:glint(-29+f*3,-9+sin(a)*4,3)
    if k in [11,18,22,24]:glint(cos(a)*32,sin(a)*32,4)
    match k:
        0:
            box(-38,-6,46,13,ink)
            box(-38,-4,45,7,iron)
            for i in 5:box(-36+i*8,-4,3,7,rim)
            for j in 35:
                var h=13-int(j*.36)
                box(j-6,-h,1,h*2+1,ink)
                box(j-6,1-h,1,h*2-2,iron)
                var y=(j+f*3)%10
                box(j-6,-h+2,1,2,rim)
                if y<3:box(j-6,-h+3,1,maxi(1,h*2-6),c)
            sparks(29,0,9,5)
        1,14,17,35:
            var num=12 if k==1 else 4 if k==14 else 8
            var radius=23 if k==1 else 26
            for i in num:
                var q=a*.5+i*TAU/num
                if k==1:
                    var v=Vector2.from_angle(q)*31
                    var u=Vector2.from_angle(q+.27)*21
                    bar(v.x,v.y,u.x,u.y,ink,5)
                    bar(v.x,v.y,u.x,u.y,rim,3)
                elif k==17:ray(q,20,30,ink,8);ray(q,24,29,rim,5)
                else:arc(0,0,31,q,q+.84,c,3)
            ball(0,0,radius,ink)
            ball(0,0,radius-3,iron)
            arc(0,0,radius-5,0,TAU,c,2)
            for i in num:ray(i*TAU/num+a*.5,7,18,rim if k!=35 else c,3)
            ball(0,0,9,ink)
            ball(0,0,6,c)
            ball(-2,-2,2,white)
            glint(20*cos(a),20*sin(a),4)
        2,25:blade(4,0,k==25)
        3:
            for i in 3:bar(-36,8*i-9,-6,0,c,2)
            for i in 42:
                var h=1+int((42-i)*.25)
                box(i-10,-h,1,h*2,ink)
                box(i-10,1-h,1,h,c)
            glint(31,0,3+f%6)
        4,21:
            for side in [-1,1]:
                var h=side*(15-12*s)
                bar(-28,0,4,h,ink,8)
                bar(-28,0,4,h,iron,5)
                bar(4,h,29,h*.45,c,5)
                bar(4,h-2,29,h*.45-2,white,2)
            ball(-10,0,6,ink);ball(-10,0,4,rim)
            sparks(30,0,9)
        5:
            box(-40,-4,80,9,"a02e7799")
            box(-40,-2,80,5,c);box(-40,0,80,1,white)
            for i in 3:glint((f*7+i*27)%78-39,0,4+i*2)
        6:
            for i in 3:box(-37+(f*4+i*9)%17,i*5-5,16,1,c)
            box(-10,-5,22,11,ink);box(-10,-3,23,7,c)
            ball(13,0,4,white);box(-6,-2,17,2,white)
            glint(-11,0,3+f%5)
        7,20:
            for j in 3:
                for i in 19:
                    var x=i*4-37
                    var y=sin(i*.58-a+j*.6)*(i*.47)
                    var h=(5+i*.56)*(1.-j*.32)
                    if k==20:h*=minf(1.,(19-i)*.33)
                    ball(x,y,h,["c82f25",c,white][j])
            for i in 9:box((f*4+i*19)%72-36,-22+int(sin(i)*7),3,2,c)
        8,27:
            for j in 2:
                var y=0
                for i in 10:
                    var v=0 if i==9 else int(sin(i*12.23+f*5+j*3)*11)
                    bar(i*8-40,y,i*8-32,v,c,4-j*3)
                    if not j:bar(i*8-40,y,i*8-32,v,white)
                    y=v
            glint(22*sin(a),0,8)
        9,28:
            ball(0,0,14,ink);ball(0,0,11,iron)
            for i in 4:arc(0,0,16,a+i*PI*.5,a+i*PI*.5+1,c,3)
            ball(0,0,6,c);ball(-2,-2,3,white)
            sparks(0,0,23)
        10:
            for i in 80:
                var h=sin(i*.17+a)*7
                for j in [-1,1]:box(i-40,j*h,2,2,c)
            for i in 3:
                var x=38-(f*7+i*27)%78
                box(x-1,-5,3,11,white);box(x-5,-1,11,3,white)
        11,18,22:
            for i in 8:
                var q=i*PI/4+a*.25
                arc(0,0,36,q,q+.7,c,2)
                if k==11:
                    arc(0,0,30,q,q+.35,white)
                    ray(q,29,36,c,2)
                elif k==18:
                    ray(q,23,38,c,3)
                    ray(q,29,36,white)
                else:arc(0,0,25,q,q+.61,rim,2)
        12,13,19:
            for i in 51:
                var x=roundi(7*cos(i*PI/50-PI/2)) if k==12 else int(i*.25) if k==13 else 0
                box(x-12,i-25,21,1,ink)
                box(x-10,i-25,17,1,iron)
                box(x+3,i-25,3,1,rim)
                if k==19 and i%10<6:box(8,i-25,10-i%10,1,c)
                if k==13 and i%13<6:box(x-7,i-25,8,1,c)
            if k==12:
                box(-3,-16,3,30,c);box(-9,-7,15,3,c)
            for i in [-22,21]:ball(-3,i,2,rim)
            glint(10,4*f-22,5)
        15,29,33:
            for j in range(-3,4):
                var h=7+int(abs(sin(a+j*5))*19)
                bar(j*8,5,j*9+4,-h,ink,7)
                bar(j*8,5,j*9+4,-h,c,4)
                bar(j*8,2,j*9+4,-h,white)
            sparks(0,-13,22)
        16:
            for i in 3:bar(-34+i*2,i*3,34-i*2,i*3,["387346",c,"bff56b"][i],5)
            for j in 9:
                var y=-((f*3+j*13)%31)
                ball(j*8-32,y,4,c);ball(j*8-33,y-1,2,white)
        23:
            box(-18,-18,36,36,ink);box(-16,-16,32,32,"884a32")
            for i in 5:box(-15+i*6,-15,2,30,rim)
            for i in [-1,1]:bar(-15,15*i,15,-15*i,c,4)
            glint(13,-14+f*2,4)
        24:
            for j in [-1,1]:
                arc(0,0,24,j*1.6-.99,j*1.6+.99,c,6)
                for i in range(-2,3):ray(j*1.6+i*.4,12+5*sin(a),24,white,3)
        26:
            for j in [-1,1]:arc(0,0,31-12*s,j*1.57-1.4,j*1.57+1.4,c,5)
            sparks(0,0,23,14)
        30:
            for i in range(-2,3):
                var v=8*i
                bar(-34,v*1.6,24,v,c,3)
                bar(24,v,33,v-7,white,2)
                glint(21-f*3,v,3)
        31,32:
            var q=-1.6+t*3.1
            arc(0,0,35,q-1.2,q,c,4)
            arc(0,0,36,q-.9,q,white,2)
            if k==32:arc(0,0,30,q-1.7,q,c,2)
            else:glint(34*cos(q),34*sin(q),5)
        34:
            for j in range(-2,3):bar(-26,j*6,10,j*3,c,2)
            glint(12,0,9+int(s*13));sparks(12,0,24)
func _initialize():
    for k in 36:
        c=COLORS[k]
        for j in 12:
            f=j;t=j/12.;a=t*TAU
            offset=Vector2i(j*80,k*80)
            cel(k)
    sheet.save_png("res://art/attacks.png")
    quit()
