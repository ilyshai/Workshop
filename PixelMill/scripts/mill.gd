extends RefCounted
# Logical pixel coordinates. Three planes share a single light direction.
var canvas:Image
var rng=RandomNumberGenerator.new()
const D="282332"
const S="463945"
const R="845147"
const H="bb8060"
const M="64535a"
const L="a68677"
func n(a,b):return rng.randi_range(a,b)
func r(x,y,w,h,c):
    var rect=Rect2i(int(x),int(y),int(w),int(h)).intersection(Rect2i(0,0,600,270))
    if rect.has_area():canvas.fill_rect(rect,Color(c))
func line(x,y,a,b,c,w=1):
    var count=maxi(1,maxi(abs(a-x),abs(b-y)))
    for i in count+1:
        var t=float(i)/count
        r(round(lerpf(x,a,t)),round(lerpf(y,b,t)),w,w,c)
func plate(x,y,w,h,c,hi):
    r(x,y,w,h,D)
    r(x+1,y+1,w-2,h-3,c)
    r(x+1,y+1,w-3,1,hi)
    r(x+1,y+2,1,h-5,hi)
    r(x+w-4,y+2,3,h-4,S)
func pipe(x,y,w,h):
    plate(x,y,w,h,R,H)
    r(x+2,y+3,w-3,2,L)
    r(x+1,y+h-4,w-2,2,S)
    for j in range(0,w,23):
        r(x+j,y+2,6,1,"d29e77")
        r(x+j+3,y+5,3,2,"70403e")
        r(x+j+8,y+6,3,1,S)
    for i in range(x+12,x+w,56):
        plate(i,y-2,7,h+4,M,L)
        r(i+2,y,2,2,"d6b190")
func cable(x,y,w,drop):
    for i in w:
        var t=float(i)/w
        r(x+i,y+round(drop*4*t*(1-t)),1,2,D)
func panes(x,y,a,b,col):
    r(x-3,y-3,a*10+5,b*13+5,D)
    for i in a:
        for j in b:
            var u=x+i*10
            var v=y+j*13
            var tone=Color(col).darkened(n(0,2)*.07+j*.06)
            if n(0,9)==0:tone=Color(S)
            r(u,v,8,11,tone)
            r(u,v,8,2,tone.darkened(.2))
            if (i+j)%3==0:line(u+1,v+6,u+4,v+3,tone.lightened(.13))
            if n(0,4)==1:
                for k in 4:r(u+k,v,1,7-2*k,D)
    plate(x-5,y+b*13,a*10+9,5,M,L)
func yard(z):
    var dusk=z==4
    for i in 12:r(0,i*9,600,9,Color("755268" if dusk else "655d77").lerp(Color("f3ab72" if dusk else "e5b391"),i*.09))
    for j in 17:
        var x=n(0,600)
        var y=n(10,65)
        for i in 7:r(x+n(-26,22),y+n(0,6),n(15,57),n(2,5),"be7b69" if dusk else "b18e91")
    for x in [80,123,390,407,518]:
        var y=n(2,38)
        for i in 5:
            r(x-i,y+16*i,10+i*2,18,"715260")
            r(x-i,y+16*i,3,17,"a47169")
            r(x-i-1,y+16*i,12+2*i,2,"504357")
    for x in range(-10,600,75):
        var y=n(50,87)
        r(x,y,75,105,"695362")
        r(x,y,75,3,"493e53")
        for i in 9:
            r(x+4+i*8,y+7,6,16,"463e54")
            if n(0,3)==0:r(x+4+i*8,y+12,5,4,"ce875b")
    for x in [0,465]:
        var y=35 if x==0 else 56
        r(x,y,155,130,"744747")
        for i in 130:r(x+n(0,145),y+n(0,108),n(4,11),3,[R,"654047","915b4c"][n(0,2)])
        plate(x,y,155,7,S,L)
        panes(x+18,y+15,11,3,"997775")
    for x in [135,430]:
        plate(x,25,8,140,M,L)
        for y in [29,37]:
            r(x-11,y,31,3,D)
            cable(x,y,295,31 if y==29 else 45)
            cable(x-295,y,295,28)
    if dusk:
        for x in [25,255,485]:
            plate(x,86,217,60,"773f3d","c37954")
            for i in 15:plate(x+3+i*14,89,5,55,R,H)
            for i in [8,175]:plate(x+i,145,35,10,S,M)
            plate(x+78,88,61,55,R,H)
            for i in 8:r(x+81,94+6*i,54,2,S)
    else:
        for x in range(-40,600,36):
            r(x,109,36,45,"50404a")
            for i in 7:r(x+i*5,110,3,44,"645058")
            plate(x,105,4,50,S,M)
        pipe(0,96,600,9)
    for i in 195:
        var x=n(0,600)
        var y=n(135,154)
        r(x,y,9,22,"423642")
        for j in 4:line(x+4,y+8,x+n(-4,12),y-n(0,6),["725247","956645","5d4744"][n(0,2)],2)
func hall(z):
    var wall=[S,"60464a","465354","35354a",S,"674247"][z]
    r(0,0,600,160,wall)
    for i in 550:
        var x=n(0,599)
        var y=n(0,145)
        r(x,y,n(3,14),3,Color(wall).darkened(.09))
    for x in range(0,600,120):
        if z in [1,5]:panes(x+17,19,9,4,"e69a63" if z==5 else "d39a78")
        if z==2:
            if x==240:panes(x+20,26,8,4,"a4b9a2")
            for j in 3:
                var u=x+6+36*j
                var y=83 if x==240 else 54
                plate(u,y,36,156-y,"526061","959781")
                plate(u+5,y+7,26,17,S,M)
                r(u+8,y+10,19,9,"b6a784")
                line(u+17,y+18,u+n(10,24),y+11,D)
                for k in 3:
                    for m in 3:
                        r(u+7+k*8,y+28+m*6,5,4,D)
                        r(u+8+k*8,y+28+m*6,3,2,["b75c43","bf9257",M][n(0,2)])
                for k in 4:r(u+8,137+3*k,19,1,D)
        if z==3:
            r(x+15,53,90,102,"212032")
            for i in 18:
                r(x+15+i,52-i,90-2*i,2,D)
                r(x+15+i,52-i,90-2*i,1,M)
            for i in 6:r(x+25+i*14,55,4,99,"393547")
            plate(x+12,51,7,106,M,L)
            plate(x+103,51,7,106,M,L)
        plate(x-6,0,14,158,S,M)
        for y in [23,73,125]:plate(x-9,y,20,7,M,L)
    if z in [1,5]:
        pipe(0,84,600,10)
        for x in ([50,290,504] if z==1 else [100,262,424]):
            plate(x,78,65,80,R,H)
            plate(x-3,73,71,10,M,L)
            for j in 6:r(x+5+j*9,85,5,60,S)
            if z==5:
                for radius in [37,34,30,25,20,16,11,7]:
                    var col={37:D,34:L,30:M,25:D,20:R,16:S,11:H,7:M}[radius]
                    for y in range(-radius,radius+1):
                        var dx=int(sqrt(radius*radius-y*y))
                        r(x+31-dx,114+y,dx*2+1,1,col)
            else:
                plate(x+8,96,49,32,S,M)
                for j in 4:r(x+14,101+5*j,35,3,D)
    if z==3:
        for y in [92,111,135]:pipe(0,y,600,14)
    pipe(0,1,600,12)
    for x in range(-37,600,163):
        cable(x,9,163,n(14,32))
        cable(x,9,163,n(6,23))
        var y=n(19,38)
        r(x+64,0,2,y,D)
        r(x+93,0,2,y,D)
        plate(x+55,y,49,7,S,M)
        var lamp="a5ced2" if z in [2,3] else "ffbd74"
        r(x+59,y+6,40,4,lamp)
        r(x+61,y+6,36,2,"fff1c2")
        for i in 60:
            for j in 2:
                var width=18+i/2+j*4
                var rect=Rect2i(x+79-width,y+10+i,2*width,1).intersection(Rect2i(0,0,600,270))
                if rect.has_area():
                    var src=canvas.get_region(rect)
                    src.fill(Color(lamp,.065*(1.-i/60.)))
                    canvas.blend_rect(src,Rect2i(0,0,rect.size.x,1),rect.position)
func build(z):
    rng.seed=2012+z
    canvas=Image.create(600,270,false,Image.FORMAT_RGBA8)
    if z in [0,4]:yard(z)
    else:hall(z)
    ground(z)
    weather(z)
    var lower=canvas.get_region(Rect2i(0,0,600,240))
    canvas.blit_rect(lower,Rect2i(0,0,600,240),Vector2i(0,30))
    roof(z)
    return ImageTexture.create_from_image(canvas)

func weather(z):
    for i in 145:
        var x=n(0,598)
        var y=n(94 if z in [0,4] else 20,144)
        for k in n(1,4):
            var u=x+n(-4,4)
            for j in n(2,15):
                var c=canvas.get_pixel(u,y+j) if u>=0 and u<600 else Color(S)
                r(u,y+j,1,1,c.darkened(.13))
    for i in 490:
        var x=n(0,592)
        var y=n(98 if z in [0,4] else 12,151)
        var c=canvas.get_pixel(x,y)
        r(x,y,n(1,4),1,c.darkened(.19))
        if i%3==0:r(x,y+1,2,1,c.lightened(.18))
    for y in 240:
        for x in 600:
            var edge=smoothstep(125.,280.,absf(x-300.))
            var shade:float=.24*edge+.28*smoothstep(174.,239.,y)+.18*smoothstep(119.,152.,y)*(1.-smoothstep(153.,162.,y))
            if z!=0 and z!=4:
                shade+=.24*(1.-smoothstep(0.,38.,y))+.095*(1.+cos((x-2)*TAU/120.))
            var c=canvas.get_pixel(x,y)
            canvas.set_pixel(x,y,c.lerp(Color("170f23"),floor(shade*18.)/18.))

func roof(z):
    if z in [0,4]:
        var sky=Color("755268" if z==4 else "655d77")
        for i in 6:r(0,i*5,600,5,sky.darkened((5-i)*.065))
        for i in 8:
            var x=215+i*11
            var y=12+n(-5,5)
            line(x,y,x+2,y+2,D)
            line(x+2,y+2,x+5,y,D)
        return
    r(0,0,600,30,"231e2b")
    for x in range(0,600,10):r(x,0,2,30,"39303b")
    for x in range(0,600,48):
        for d in [0,1]:
            line(x,5+d,x+24,26+d,M,2)
            line(x+24,26+d,x+48,5+d,M,2)
        plate(x-2,0,6,30,S,L)
        if x%144==0:cable(x,3,144,21)
    plate(0,23,600,7,S,M)
    pipe(0,0,600,8)

func ground(z):
    var base=Color(["78625d","735859","526160","414158","75534a","694549"][z])
    r(0,152,600,88,D)
    for j in 4:
        var y=[154,171,192,216][j]
        var h=[16,20,23,24][j]
        var step=[105,64,33,96,88,75][z]+j*4
        for x in range(-step+j*9,600,step):
            var tone=base.darkened(.065*j+n(0,3)*.035)
            r(x,y,step-1,h,tone)
            r(x,y,step-2,1,tone.lightened(.23))
            r(x,y,1,h,tone.lightened(.1))
            for i in 10:r(x+n(1,step-8),y+n(2,h-1),n(1,6),1,tone.darkened(.19))
            match z:
                0:
                    var u=x+54
                    for i in 8:
                        var v=u+n(-6,5)
                        line(u,y+i*2,v,y+i*2+2,S)
                        u=v
                1,5:
                    for u in [x+3,x+step-6]:
                        for v in [y+3,y+h-4]:
                            r(u,v,3,2,D)
                            r(u,v,2,1,L)
                    if z==1:
                        for k in range(8,step-9,7):
                            for m in range(3,h-2,5):
                                var slope=2 if k%2 else -2
                                line(x+k,y+m,x+k+slope,y+m+2,M)
                                line(x+k,y+m-1,x+k+slope,y+m+1,L)
                2:
                    if n(0,6)==0:line(x+13,y,x+6,y+h-1,S)
                3:
                    for k in range(4,step-4,5):
                        r(x+k,y+3,3,h-6,"232237")
                        r(x+k,y+3,1,h-6,"697286")
    if z==4:
        for i in 1800:r(n(0,599),n(155,239),n(2,5),2,[S,D,M,L,R][n(0,4)])
        for x in range(-10,600,34):
            plate(x,155,15,85,"513837",R)
            r(x+4,157,2,79,"7c5140")
        for y in [174,215]:
            plate(0,y,600,8,R,L)
            r(0,y+1,600,2,"be9d87")
            for x in range(-9,600,34):r(x,y+5,9,3,D)
    if z==2:
        for x in range(-10,600,93):
            plate(x,179,92,27,"30343b","86938a")
            for i in range(4,89,4):r(x+i,182,2,19,"414749")
    if z==5:
        for y in [175,220]:
            r(0,y,600,9,D)
            for x in range(-8,600,14):line(x,y+1,x+6,y+6,"d19148",4)
        for x in [68,255,440]:
            plate(x,190,84,21,S,L)
            for k in range(5,79,6):r(x+k,194,4,12,D)
    if z==0:
        for x in [75,282,455]:
            var y=n(180,212)
            for i in 12:
                var w=n(19,46)
                r(x-w,y+i,2*w,1,D)
                r(x-w+5,y+i,2*w-11,1,"484253")
                r(x+n(-15,5),y+i,n(6,17),1,L if i%4==0 else M)
    for i in 90:
        var x=n(0,600)
        var y=n(151,158)
        r(x,y,7,3,D)
        r(x+1,y,4,1,M)
