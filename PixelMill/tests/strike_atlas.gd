extends SceneTree
func _initialize():
    var img=load("res://art/attacks.png").get_image()
    var names=preload("res://scripts/arsenal.gd").NAMES+["Пламя волка","Клешня","Вой","Груз","Укус волка","Когти","Хватка","Пике","Грозовой шар","Волна","Рога","Ключ","Клинок","Молот","Кулаки","Магнитный диск"]
    for k in 36:
        var seen={}
        for i in 12:
            var frame=img.get_region(Rect2i(i*80,k*80,80,80))
            if not frame.get_used_rect().has_area() or seen.has(hash(frame.get_data())):
                push_error("Invalid cel %d %d"%[k,i])
                quit(1)
                return
            seen[hash(frame.get_data())]=true
        if OS.get_cmdline_user_args().size():
            var path=OS.get_cmdline_user_args()[0].path_join("%02d %s.png"%[k+1,names[k]])
            img.get_region(Rect2i(0,80*k,960,80)).save_png(path)
    print("PASS 36 x 12 attack cels")
    quit()
