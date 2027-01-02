extends SceneTree
func _initialize(): call_deferred("run")
func key(code, pressed):
    var e = InputEventKey.new()
    e.keycode = code
    e.pressed = pressed
    Input.parse_input_event(e)
func run():
    var g = load("res://main.tscn").instantiate()
    root.add_child(g)
    current_scene = g
    await process_frame
    root.get_node("Localizer").overlay.hide()
    root.get_node("Cartridge").ink.set_shader_parameter("hud", false)
    g.set_meta("trailer",true)
    g.start_game(true)
    g.cinematics.finish(true)
    var n = 0
    for room in [0,10,20,30,40,9,19,29,39,49]:
        g.room = room
        g.defeated_rooms.clear()
        g.enter_room()
        g.mode = "play"
        g.hero = Vector2(335,g.FLOOR)
        g.vel = Vector2.ZERO
        g.facing = 1
        g.camera_x = 480
        g.enemy_x = 580
        g.room_intro_time = 0
        g.vision_time = 20 if g.sector_index()==2 else 0
        g.enemy_hp = 2000
        g.enemy_attack_cooldown = 0.18
        g.weapon_index = 2
        for i in range(48):
            g.health = g.max_health()
            if i==0: key(KEY_D,true)
            if i==18: key(KEY_D,false)
            if i in [14,25,36]: key(KEY_J,true)
            if i in [15,26,37]: key(KEY_J,false)
            await process_frame
            await RenderingServer.frame_post_draw
            root.get_texture().get_image().save_png("/tmp/reel/%04d.png"%n)
            n+=1
    quit()
