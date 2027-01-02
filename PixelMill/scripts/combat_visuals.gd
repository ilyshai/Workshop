extends RefCounted
const ReplacementEnemies = preload("res://scripts/replacement_enemies_102.gd")
const NAMES := ["Паук-охотник", "Бронированный жук", "Штурмовой дрон", "Механическая гончая", "Стальной богомол"]
# Visible bottom of each 280px atlas cell. Separate values prevent empty
# transparent padding from lifting the feet when animation frames change.
const ENEMY_FEET := [[219,219,220,218],[221,223,221,223],[196,195,198,197],[158,157,157,155],[194,192,193,193]]
const BOSS_FEET := ENEMY_FEET
const BOSS_ROWS := [0, 3, 2, 1, 4]
const COLORS := [Color("f0b776"), Color("ed926b"), Color("7ed8ed"), Color("9dd6b7"), Color("b7b2eb")]

const FACTORY_RECTS := [[28, 107, 239, 171], [305, 99, 219, 178], [572, 95, 244, 185], [860, 100, 232, 177], [42, 353, 200, 197], [305, 341, 233, 215], [576, 285, 244, 263], [852, 353, 241, 198], [31, 637, 233, 155], [314, 606, 217, 194], [575, 626, 243, 165], [851, 638, 241, 144], [43, 855, 203, 198], [301, 898, 242, 147], [583, 866, 225, 184], [854, 845, 233, 275], [43, 1125, 214, 213], [295, 1143, 244, 187], [585, 1127, 222, 203], [849, 1125, 251, 209]]
const BEAST_RECTS := [[30, 254, 404, 327], [450, 185, 407, 396], [871, 234, 418, 346], [1303, 261, 418, 320], [1746, 87, 404, 493]]
const District = preload("res://scripts/district.gd")
const Brass = preload("res://scripts/brass.gd")
const CAST = preload("res://art/cast16.png")
const HEIGHTS = [33,39,33,39,39,40,29,21,36,39,29,26,46,22,50,45,27,34,37,52,27,28,40,52,68,80,74,85,92]

static func sprite_bounds(_texture: Texture2D, kind: int, boss: bool) -> Rect2:
    var rects := BEAST_RECTS if boss else FACTORY_RECTS
    var r: Array = rects[posmod(kind, rects.size())]
    return Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3]))

static func enemy(c: CanvasItem, texture: Texture2D, kind: int, frame: int, pos: Vector2, time: float, direction: float, boss: bool, hurt: float, windup: float, strike: float, death: float = 0.0, world: Transform2D = Transform2D.IDENTITY) -> void:
    var id := 24 + posmod(kind,5) if boss else posmod(kind,20)
    var pose := clampi(frame,0,3) if boss else (3 if strike > 0 else 2 if windup > 0 else posmod(frame,2))
    var source := Rect2(128*pose,96*id,128,96)
    var width := 180.0 if boss else 88.0
    var height := float(HEIGHTS[id])*2
    var alpha := clampf(death/.55,0,1) if death>0 else 1.0
    var facing_sign := -1.0 if direction < 0 else 1.0
    var lift := 3.0*sin(time*3.0) if id in [3,4,5,10,11] else 0.0
    if not boss and id in [3,4]: lift+=strike*8
    var impulse := sin(PI*clampf(strike,0,1))
    var recoil := (-8.0 if id in [5,6,7,8,9] else 14.0)*impulse-6*windup
    var anchor := pos+Vector2(facing_sign*recoil,0) + Vector2(facing_sign*(strike*3.0-hurt*2.0),lift)
    if not boss and "arsenal" in c: anchor += c.arsenal.motion(id,pos.x)
    var tilt := facing_sign*(.07*impulse-.045*windup)+facing_sign*(.025*strike-.018*windup+.62*(1.0-alpha))
    var mounted=false
    if not boss and "arsenal" in c and id in c.arsenal.MOUNT:
        for e in c.arsenal.live:
            if e.id==id and e.age>=0:
                mounted=true
                anchor=pos+c.arsenal.mounted_offset(e)
                facing_sign=e.d
                tilt=c.arsenal.pitch(e)
                break
    District.contact(c,anchor,width*.46,alpha)
    c.draw_set_transform_matrix(world * Transform2D(tilt, Vector2(facing_sign,1),0.0,anchor.round()))
    var tint := Color("ffbda5") if hurt>0 else District.light(c,anchor.x)
    tint.a = alpha
    if boss:
        Brass.titan(c,kind,tint)
    else:
        Brass.robot(c,id,pose,tint)
        Brass.panel(c,id,windup,strike,tint.a)
        if id in [0,1] and (mounted or windup>0):
            var spin=time*(28 if mounted else 8+windup*12)
            if id==1:
                var hub=Vector2(26,-31)
                for j in 10:
                    var v=Vector2.from_angle(spin+j*TAU/10)
                    c.draw_line(hub+v*17,hub+v*21,Color("f7c997"),2)
                c.draw_arc(hub,14,spin,spin+1.6,9,Color("fff1bf"),1.8)
            else:
                for j in 3:
                    var x=14+j*10
                    var y=sin(spin+j)*((43.-x)*.31)
                    c.draw_line(Vector2(x,-34+y),Vector2(x+4,-34+y*.65),Color("ffe2a6"),2)
    c.draw_set_transform_matrix(world)
    var accent: Color = COLORS[posmod(kind, COLORS.size())]
    if windup > 0.0 and death <= 0.0:
        var marker := pos + Vector2(direction * width * 0.30, -height * 0.55)
        c.draw_circle(marker, 4.0 + windup * 4.0, Color(accent, 0.3 + windup * 0.4))
        c.draw_arc(marker, 12, -PI * 0.5, -PI * 0.5 + TAU * clampf(windup, 0.01, 1), 20, accent, 2, true)
        if not boss:
            # Each active factory robot gets a compact, distinctive cue.
            match kind:
                0: # drill: sparks around the bit before diving
                    for i in range(3):
                        var a := time * 7.0 + float(i) * TAU / 3.0
                        c.draw_circle(marker + Vector2(cos(a), sin(a)) * 8.0, 1.4, Color("e8b77d", 0.5))
                1: # saw: bright teeth turn around the cutting tool
                    for i in range(4):
                        var a := time * 10.0 + float(i) * TAU / 4.0
                        c.draw_circle(marker + Vector2(cos(a), sin(a)) * 9.0, 1.3, Color("ffd39b", 0.55))
                2: # loader: three compact cargo warning blocks
                    for i in range(3):
                        c.draw_rect(Rect2(marker + Vector2((i - 1) * 6.0 - 2, -16), Vector2(4, 4)), Color("e8bc7d", 0.5))
                3: # piston: local wisps hint at the smoke attack
                    for i in range(3):
                        c.draw_circle(marker + Vector2(direction * (4 + 5 * i), -4.0 - 2.0 * i), 2.5 + i, Color(0.64, 0.70, 0.68, 0.22))
                4: # welder: concentrated charge instead of a screen-wide flash
                    c.draw_circle(marker, 3.0 + windup * 2.0, Color("ffdf9c", 0.25 + windup * 0.35))
                7: # riveter: warning flecks before its lunge
                    for i in range(3):
                        c.draw_circle(marker + Vector2(direction * (4.0 + i * 5.0), float(i - 1) * 4.0), 1.3, Color("f2b98c", 0.45))
                8: # magnet: two pulsing polarity points
                    for side in [-1.0, 1.0]:
                        c.draw_circle(marker + Vector2(0, side * (8.0 + sin(time * 5.0))), 1.8, Color("80e6e0", 0.5))
    if strike > 0.0 and death <= 0.0 and not mounted:
        # Short flecks, with no large line obscuring the target.
        var origin := pos + Vector2(direction * width * 0.35, -height * 0.46)
        for i in range(4 if boss else 3):
            var a := float(i) * TAU / 4.0 + time * 2.0
            var fleck := origin + Vector2(cos(a) * 10.0, sin(a) * 7.0) * (1.1 - strike * 0.3)
            c.draw_circle(fleck, 1.5 + strike * 0.9, Color(accent, 0.55 * strike))
        if boss:
            for i in range(3):
                c.draw_circle(pos + Vector2(float(i - 1) * 18.0 + direction * 20.0, -2.0), 2.5 + strike * 2.0, Color(accent, 0.25 * strike))

static func impact(c: CanvasItem, pos: Vector2, life: float, direction: float, heavy: bool) -> void:
    if life <= 0.0:
        return
    var p := 1.0 - clampf(life / 0.22, 0, 1)
    var color := Color("ffc989") if not heavy else Color("9ee9ff")
    c.draw_arc(pos, 8 + p * 32, 0, TAU, 24, Color(color, (1 - p) * 0.8), 2, true)
    for i in range(7):
        var a := float(i) * TAU / 7 + direction * 0.25
        var ray := Vector2(cos(a), sin(a))
        c.draw_line(pos + ray * (5 + p * 10), pos + ray * (16 + p * 38), Color(color, 1 - p), 2, true)
