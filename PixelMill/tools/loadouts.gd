extends SceneTree
# Bake the mechanic's loadouts on a 1.6 world-unit pixel grid.
const B=preload("res://scripts/brass.gd")
const D="1b121e"
const S="463040"
const M="836878"
const H="d4b8a0"
const L="fff0c8"
const G="ee9d3e"
var sheet=Image.create(112*20,96*5,false,Image.FORMAT_RGBA8)
var src=B.HERO.get_image()
var org:Vector2i
func dot(p,col):
    var at=org+Vector2i(p.round())
    if at.x>=0 and at.x<sheet.get_width() and at.y>=0 and at.y<480:sheet.set_pixelv(at,Color(col))
func ball(p,r,col):
    for x in range(-r,r+1):
        for y in range(-r,r+1):
            if x*x+y*y<=r*r+r:dot(p+Vector2(x,y),col)
func bar(p,q,w,col):
    var n=maxi(1,ceili(p.distance_to(q)*1.5))
    for i in n+1:ball(p.lerp(q,i/float(n)),w,col)
func grip(p):
    ball(p,5,D)
    ball(p,4,"844127")
    for j in 3:
        var q=p+Vector2(-2+j*2,-2+j%2)
        bar(q,q+Vector2(-1,3),0,"ed9959")
        dot(q,L)
        dot(q+Vector2(1,1),S)
    bar(p+Vector2(-3,1),p+Vector2(-1,-1),1,"a4552e")
    dot(p+Vector2(-2,-1),H)
func gear(p,ang,k):
    var u=Vector2.from_angle(ang)
    var v=u.orthogonal()
    var length=[12,10,24,7,10][k]
    var head=p+u*length
    if k<3:
        bar(p-u*7,head,2,D)
        bar(p-u*6,head,1,"8a4c30" if k else M)
        bar(p-u*6-v,head-v,0,H)
        ball(p-u*7,2,D)
        ball(p-u*7,1,G if k else H)
    match k:
        0:
            for j in [-1,1]:
                var q=head+v*4*j
                for a in [2,1]:
                    var col=D if a==2 else H if j<0 else M
                    bar(head-u*3,q,a,col)
                    bar(q,q+u*4,a,col)
                dot(q-v,L)
            bar(head-u*3,head-u*2,1,H)
        1:
            for i in 26:
                var q=head+u*i
                var w=4 if i<17 else int((26-i)*.46)
                bar(q-v*w,q+v*w,1,D)
            for i in 26:
                var q=head+u*i
                var w=4 if i<17 else int((26-i)*.46)
                bar(q-v*w,q+v*w,0,"9cc8d8")
                bar(q,q+v*w,0,"586283")
                dot(q-v*w,"e7fbff")
                if i<16:dot(q+v,"333449")
            bar(head-u*2-v*7,head-u*2+v*7,2,D)
            bar(head-u*2-v*7,head-u*2+v*7,1,G)
            ball(head-u*2,2,D);ball(head-u*2,1,"72e7f0")
        2:
            for j in range(-11,12):
                var q=head+v*j
                var w=7 if abs(j)>=8 else 6
                bar(q-u*w,q+u*w,1,D)
            for j in range(-11,12):
                var q=head+v*j
                var w=7 if abs(j)>=8 else 6
                bar(q-u*w,q+u*w,0,M if abs(j)>8 else S)
                dot(q+u*w,H)
                dot(q+u*(w-1),M)
                if abs(j)==8:bar(q-u*w,q+u*w,0,D)
                if abs(j)==9:bar(q-u*w,q+u*w,0,H)
                if abs(j)<7:
                    for m in range(-4,5):
                        if (j+m+20)%7<3:dot(q+u*m,"ab6234")
            ball(head,4,D);ball(head,3,G);ball(head,2,S);ball(head,1,L)
        3,4:
            var col="64edff" if k==3 else "ed94ff"
            bar(p-u*5,head,7,D);bar(p-u*5,head,6,S)
            bar(p-u*4-v*4,head-v*4,1,H)
            for j in range(-4,5,4):
                var q=head+v*j
                bar(q-u*3,q,2,D);bar(q-u*3,q,1,M)
                dot(q-u,H);dot(q-u*3,col)
            ball(p-u*3,6,D);ball(p-u*3,5,M)
            ball(p-u*3,4,S);ball(p-u*3,3,col);ball(p-u*3,2,D);ball(p-u*3,1,L)
            if k==4:
                for j in [-1,1]:
                    bar(p+v*j*7,head+v*j*7,2,D)
                    bar(p+v*j*7,head+v*j*7,1,G)
                bar(head-u*2,head+u*4,2,D)
                bar(head-u*2,head+u*4,0,col)
func body(id,k,f):
    var data=B.POSES[id]
    var progress=(f-8)/11.
    var action=f>=8
    var back=sin(PI*clampf(progress/.36,0,1))
    var swing=smoothstep(.22,.51,progress)-smoothstep(.65,1,progress)
    var drop=smoothstep(.42,.65,progress)-smoothstep(.68,1,progress)
    var bob=[0,1,2,1,4,2,3,5][id]
    var lean=roundf(5*swing-3*back)+(-6 if f==5 else 7 if f==7 else 0)
    var lift=roundf(drop*3-back)+(3 if f==6 else 5 if f==7 else 0)
    var stance=Vector2(lean,bob+lift)
    var w=1.6/.38
    for y in range(-66,0):
        var sy=roundi(data[3]+(y+.5)*w)
        if sy<data[1]:continue
        for x in range(-37,31):
            var sx=roundi(data[4]+(x+.5)*w)
            if sx<data[0] or sx>=data[2]:continue
            if y>=-37+bob and y<-16+bob and x>=7:continue
            if y<-34+bob and x>13:continue
            if k in [2,3] and x<-6 and y>=-32+bob and y<-15+bob:continue
            var col=src.get_pixel(sx,sy)
            if col.a<.45:continue
            var p=Vector2(x,y)+Vector2(lean,lift)*clampf((-y-8)/23.,0,1)
            dot(p,col)
    var hand=stance+Vector2(14,-24)
    var angle=[-.98,-.84,-1.03,-.20,-.13][k]
    if f in [1,2,3,4,7]:
        hand+=Vector2(1,2*sin(f*1.6))
        angle+=.13*sin(f*1.6)
    if f==5:hand+=Vector2(-2,3);angle-=.23
    if f==6:hand+=Vector2(1,-8);angle=-1.38 if k<3 else -.66
    if action:
        hand+=Vector2(10*swing+3*back,-10*back-4*swing+drop*8)
        angle+=(-.55*back+.96*swing+.45*drop) if k<3 else (.16*swing-.1*back)
        if k>=3:hand.y=-27+lift
        if k==2:hand.y=minf(hand.y,-26.)
    var shoulder=stance+Vector2(3,-32)
    var elbow=shoulder.lerp(hand,.5)+Vector2(-2,6-4*swing)
    for pair in [[shoulder,elbow],[elbow,hand]]:
        bar(pair[0],pair[1],5,D)
        bar(pair[0],pair[1],4,"613127")
        bar(pair[0]-Vector2(0,1),pair[1]-Vector2(0,1),2,"a05232")
        bar(pair[0]-Vector2(0,3),pair[1]-Vector2(0,3),0,"e09a57")
    ball(elbow,4,D);ball(elbow,3,S);ball(elbow,2,"99522d");dot(elbow-Vector2.ONE,L)
    var cuff=elbow.lerp(hand,.52)
    ball(cuff,4,D);ball(cuff,3,"794633")
    bar(cuff-Vector2(1,2),cuff+Vector2(1,2),1,"bd753a")
    dot(cuff-Vector2(1,2),L)
    gear(hand,angle,k)
    if k<3:grip(hand)
    if k==2 or k==3:
        var near=stance+Vector2(-10,-32)
        var fist=hand-Vector2.from_angle(angle)*7 if k==2 else stance+Vector2(-7,-23-4*swing)
        var bend=near.lerp(fist,.5)+Vector2(-2,5)
        for pair in [[near,bend],[bend,fist]]:
            bar(pair[0],pair[1],5,D);bar(pair[0],pair[1],4,"673424")
            bar(pair[0]-Vector2(0,2),pair[1]-Vector2(0,2),1,"ba6c39")
        if k==2:
            for i in [0.2,0.44,0.72]:
                var q=bend.lerp(fist,i)
                bar(q-Vector2(0,3),q+Vector2(-1,3),1,D)
                bar(q-Vector2(0,3),q+Vector2(-1,2),0,G)
            grip(fist)
        else:gear(fist,-.55,3)
        ball(near,5,D);ball(near,4,"693128");ball(near-Vector2(0,1),3,"a05c31")
        bar(near-Vector2(2,3),near+Vector2(2,-3),0,G);dot(near,L)
func _initialize():
    for k in 5:
        for f in 20:
            org=Vector2i(38+112*f,90+96*k)
            body(f if f in [1,2,3,4] else 0,k,f)
    sheet.save_png("res://art/loadouts.png")
    quit()
