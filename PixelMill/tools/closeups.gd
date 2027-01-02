extends SceneTree
func _initialize():call_deferred("run")
var layer=CanvasLayer.new()
func label(x,y,size,col):
    var l=Label.new()
    layer.add_child(l)
    l.position=Vector2(x,y)
    l.add_theme_font_override("font",load("res://fonts/OpenSans-CondBold.ttf"))
    l.add_theme_font_size_override("font_size",size)
    l.modulate=Color(col)
    return l
func rect(x,y,w,h,col):
    var r=ColorRect.new()
    layer.add_child(r)
    r.position=Vector2(x,y)
    r.size=Vector2(w,h)
    r.color=Color(col)
    return r
func run():
    DirAccess.make_dir_recursive_absolute("/tmp/gears")
    var g=load("res://main.tscn").instantiate()
    root.add_child(g)
    current_scene=g
    await process_frame
    root.get_node("Localizer").overlay.hide()
    root.get_node("Cartridge").ink.set_shader_parameter("hud",false)
    g.set_meta("trailer",true)
    g.start_game(true)
    g.cinematics.finish(true)
    g.set_process(false)
    g.set_physics_process(false)
    root.add_child(layer)
    layer.layer=120
    rect(0,0,960,79,"15121df5")
    rect(0,464,960,76,"15121df5")
    var progress=rect(0,535,1,5,"ffad60")
    var title=label(30,14,32,"ffdbac")
    var no=label(826,19,25,"bcaaa1")
    var subtitle=label(30,477,29,"fff0dc")
    var response=label(580,481,22,"99e0e6")
    var n=0
    g.scale=Vector2(1.65,1.65)
    g.position=Vector2(-312,-286)
    for k in [0,1,2,12,13,17,3,4,7,8,5,6,9,10,11,14,15,16,18,19]:
        var boss=k>=20
        var id=k-20
        g.room=g.BOSS_ROOMS[id] if boss else int(k/4)*10
        g.defeated_rooms.clear()
        g.enter_room()
        g.mode="play"
        g.enemy_type=0 if boss else k
        g.boss_active=boss
        g.enemy_alive=true
        g.enemy_direction=-1
        g.platforms.clear();g.hazards.clear();g.turrets.clear()
        g.vision_time=30
        g.arsenal.live.clear()
        g.weapon_index=[-1,0,1,2,4][k%5]
        if k in [3,4,5,6,8,9,10,11]:g.weapon_index=4
        if k in [12,16,18]:g.weapon_index=2
        if k in [13,17,15]:g.weapon_index=4
        g.attack_weapon_index=g.weapon_index
        g.attack_duration=.54
        g.attack_facing=1
        g.facing=1
        g.invulnerable=0
        g.vel=Vector2.ZERO
        g.enemy_hp=500
        g.enemy_state="patrol"
        var b=g.beast_bosses
        b.reset()
        var gap=240 if boss else [108,101,118,123,116,270,240,161,256,245,129,117,107,130,142,163,137,171,117,147][k]
        var x=480-gap*.5
        var ex=x+gap
        title.text=("БОСС   /   "+g.FactoryEnemies.BOSS_NAMES[id]) if boss else "МЁРТВЫЙ ЦЕХ    /    "+g.FactoryEnemies.NAMES[k].to_upper()
        no.text="%02d   /   20"%(1+n/48)
        subtitle.text=["Огненный снаряд   •   Вой   •   Бросок","Сброс груза   •   Захват клешнёй","Тройной удар   •   Медвежья хватка","Грозовой шар   •   Пике   •   Волна","Разгон   •   Таран рогами"][id] if boss else g.arsenal.NAMES[k]
        response.text="" if boss else "ОТВЕТ    /    "+g.weapon_name()
        print(k," ",title.text," ",subtitle.text)
        for i in (96 if boss else 48):
            progress.size.x=960.*(n+1)/960
            g.elapsed=n/24.
            g.camera_x=480
            g.enemy_x=ex
            g.hero=Vector2(x,g.FLOOR)
            g.attack_time=0
            g.enemy_flash=0
            g.hero_hurt_time=0
            g.enemy_strike_fx=0
            g.player_discs.clear()
            g.boss_telegraph=0
            g.boss_attack_fx=0
            if not boss:
                g.enemy_state="windup" if i<9 else "patrol"
                g.enemy_attack_duration=.5
                g.enemy_attack_timer=maxf(0,(9-i)/18.)
                if i==9:g.arsenal.fire(k,ex,-1,x)
                var duration=g.arsenal.DURATION[k]+(.18 if k in [6,9] else 0)
                for e in g.arsenal.live.duplicate():
                    e.age=(i-9)/21.*duration-(.18*e.i if k in [6,9] else 0)
                    if e.age>=g.arsenal.DURATION[k]:g.arsenal.live.erase(e)
                if i>=9:g.enemy_strike_fx=maxf(0,.2-(i-9)*.022)
                if i in range(20,25):g.hero_hurt_time=.14
                if i>=28:
                    var t=(i-28)/19.
                    if g.weapon_index!=4:g.hero.x+=maxf(0,gap-85)*smoothstep(0,.45,t)
                    g.attack_time=.54*(1.-t)
                    if g.weapon_index==4 and i>=32:g.player_discs.append({"pos":Vector2(lerpf(x,ex,sin((i-32)*PI/16.)),284-(66*sin((i-32)*PI/16.) if k in [3,4,5,10,11] else 0))})
                    if i in range(38,42):g.enemy_flash=.15
            else:
                b.clock=i/24.
                b.projectiles.clear();b.waves.clear();b.boxes.clear()
                b.primary=1
                match id:
                    0:
                        if i in range(8,33):b.projectiles.append({"x":ex-(i-8)*10,"y":281.,"vx":-260.})
                        b.howl_time=clampf((55-i)/24.,0,.9) if i>=34 else 0.
                        if i>=62:
                            b.charge=1.;g.enemy_x=ex-min(402,(i-62)*14)
                    1:
                        if i in range(6,33):b.boxes.append({"x":x,"y":40+i*8})
                        g.enemy_x=ex-185*smoothstep(29,60,i)
                        b.grip=i>=58
                    2:
                        g.enemy_x=ex-134*smoothstep(0,13,i)
                        if i>=13 and i<57:g.boss_attack_fx=maxf(0,.4-((i-13)%15)*.036)
                        b.dive_warning=.6 if i in range(57,74) else 0.
                        b.grab_time=maxf(0,(89-i)/30.) if i>=74 else 0.
                    3:
                        b.altitude=104*(1.-smoothstep(42,57,i))
                        if i in range(7,22):b.projectiles.append({"x":ex,"y":218+(i-7)*7,"split":true})
                        b.dive_warning=1 if i in range(24,56) else 0
                        b.target_x=x
                        g.enemy_x=ex-204*smoothstep(42,57,i)
                        b.land_time=.45 if i in range(56,68) else 0.
                        if i>=62:
                            for d in [-1,1]:b.waves.append({"x":g.enemy_x+(i-62)*d*9,"v":d})
                    4:
                        b.charge=1 if i in range(18,49) or i in range(65,93) else 0
                        b.charge_dir=-1 if i<49 else 1
                        g.enemy_x=ex+55*smoothstep(0,18,i)-495*smoothstep(18,49,i)+470*smoothstep(65,93,i)
                        if i<18:g.boss_telegraph=.6
            g.queue_redraw()
            await process_frame
            await RenderingServer.frame_post_draw
            root.get_texture().get_image().save_png("/tmp/gears/%04d.png"%n)
            n+=1
    quit()
