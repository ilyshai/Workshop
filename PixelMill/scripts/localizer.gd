extends CanvasLayer
const FONT = preload("res://fonts/NotoSubset.otf")
const DATA = preload("res://scripts/translation_data.gd")
const SAVE_PATH := "user://language.cfg"
var language := "ru"
var translations := {}
var ordered_keys: Array = []
var overlay: Control
var selected := 0
const LANGUAGES := ["ru", "en", "zh"]
const LABELS := ["Русский", "English", "中文"]
const RECTS := [Rect2(230, 205, 500, 65), Rect2(230, 280, 500, 65), Rect2(230, 355, 500, 65)]

func _ready() -> void:
    layer = 100
    for parts in DATA.DATA:
        translations[parts[0]] = [parts[1], parts[2]]
        ordered_keys.append(parts[0])
    ordered_keys.sort_custom(func(a, b): return a.length() > b.length())
    overlay = Control.new()
    overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    overlay.draw.connect(_draw_overlay)
    add_child(overlay)
    var cfg := ConfigFile.new()
    if cfg.load(SAVE_PATH) == OK and str(cfg.get_value("language", "code", "")) in LANGUAGES:
        language = str(cfg.get_value("language", "code", "ru"))
        overlay.hide()
    else:
        overlay.show()

func translate(value: String) -> String:
    if language == "ru": return value
    var result := value
    var index := 0 if language == "en" else 1
    for key in ordered_keys:
        if key in result: result = result.replace(key, translations[key][index])
    return result

func font(fallback: Font) -> Font:
    return FONT if language == "zh" else fallback

func open_picker() -> void:
    selected = maxi(0, LANGUAGES.find(language))
    overlay.show()
    overlay.queue_redraw()

func choose(index: int) -> void:
    language = LANGUAGES[index]
    var cfg := ConfigFile.new()
    cfg.set_value("language", "code", language)
    if cfg.save(SAVE_PATH) != OK: push_warning("Could not save language selection")
    overlay.hide()
    get_tree().call_group("language_refresh", "queue_redraw")

func _input(event: InputEvent) -> void:
    if not is_instance_valid(overlay) or not overlay.visible: return
    if (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
        var point: Vector2 = event.position * Vector2(960, 540) / get_viewport().get_visible_rect().size
        for i in range(3):
            if RECTS[i].has_point(point):
                choose(i)
                break
    elif event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_UP: selected = (selected + 2) % 3
        elif event.keycode == KEY_DOWN: selected = (selected + 1) % 3
        elif event.keycode == KEY_ENTER or event.keycode == KEY_SPACE: choose(selected)
        overlay.queue_redraw()
    get_viewport().set_input_as_handled()

func _draw_overlay() -> void:
    var sx := overlay.size.x / 960.0
    var sy := overlay.size.y / 540.0
    overlay.draw_set_transform(Vector2.ZERO, 0.0, Vector2(sx, sy))
    overlay.draw_rect(Rect2(0, 0, 960, 540), Color(0.01, 0.025, 0.035, 0.97))
    overlay.draw_rect(Rect2(190, 82, 580, 370), Color("193039"))
    overlay.draw_rect(Rect2(190, 82, 580, 370), Color("d1a372"), false, 2)
    overlay.draw_string(FONT, Vector2(245, 139), "ВЫБЕРИТЕ ЯЗЫК  /  SELECT LANGUAGE", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("f5d4a9"))
    overlay.draw_string(FONT, Vector2(386, 178), "选择语言", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("a3c8c6"))
    for i in range(3):
        var rect: Rect2 = RECTS[i]
        var box := StyleBoxFlat.new()
        box.bg_color = Color("365c60") if i == selected else Color("203d44")
        box.border_color = Color("d4b48a")
        box.set_border_width_all(1)
        box.set_corner_radius_all(12)
        overlay.draw_style_box(box, rect)
        var flag := Rect2(rect.position + Vector2(18, 15), Vector2(58, 35))
        if i == 0:
            for j in range(3): overlay.draw_rect(Rect2(flag.position + Vector2(0, j * flag.size.y / 3), Vector2(flag.size.x, flag.size.y / 3 + 1)), [Color.WHITE, Color("174ca5"), Color("c43c3c")][j])
        elif i == 1:
            overlay.draw_rect(flag, Color.WHITE)
            for j in range(7): overlay.draw_rect(Rect2(flag.position + Vector2(0, j * 5), Vector2(58, 2.5)), Color("bc343b"))
            overlay.draw_rect(Rect2(flag.position, Vector2(25, 19)), Color("263e79"))
            for j in range(3):
                for k in range(4): overlay.draw_circle(flag.position + Vector2(3 + k * 6, 3 + j * 6), 0.8, Color.WHITE)
        else:
            overlay.draw_rect(flag, Color("d72d32"))
            overlay.draw_string(FONT, flag.position + Vector2(5, 21), "★", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("ffdc55"))
        overlay.draw_string(FONT, rect.position + Vector2(100, 43), LABELS[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("f4e9d7"))
