extends Node2D
const Profile = preload("res://scripts/endless_profile.gd")
const FONT: Font = preload("res://fonts/OpenSans-CondBold.ttf")
const MENU_BG: Texture2D = preload("res://art/menu_factory_48.png")
const ITEM_ART: Texture2D = preload("res://art/shop_items_76.png")
const WEAPON_NAMES := ["КЛИНОК", "МОЛОТ", "КИБЕР-КУЛАКИ", "МАГНИТНЫЙ ДИСК"]
const WEAPON_INFO := ["БЫСТРЫЙ УДАР", "МОЩНЫЙ УДАР", "СЕРИЯ УДАРОВ", "ПРИТЯГИВАЕТ ВРАГОВ"]
const IMPLANT_NAMES := ["КИБЕР-СПИНА", "КИБЕР-ГЛАЗА", "КИБЕР-НОГИ", "КИБЕР-РУКА", "КИБЕР-ШЕЯ"]
const IMPLANT_INFO := ["ИМПУЛЬС: +10% РАДИУС, +25% УРОН", "ЗДОРОВЬЕ +25 И ЭНЕРГИЯ +50", "РЫВОК БЫСТРЕЕ; УР. 3: 20 УРОН", "УРОН ОРУЖИЯ +25%", "КРИТ: +20% ШАНС И +20% УРОН"]
const NAMES := ["УСИЛЕННЫЙ КАРКАС", "СИЛА УДАРА", "ЗАПАС ЛЕЧЕНИЯ"]
const DESCRIPTIONS := ["+20 К МАКСИМУМУ ЗДОРОВЬЯ", "+1 К УРОНУ ПО РОБОТАМ", "+1 ЗЕЛЬЕ В НАЧАЛЕ ЗАБЕГА"]
const KEYS := ["health", "damage", "supplies"]
const TABS := ["ОРУЖИЕ", "ИМПЛАНТЫ", "УСИЛЕНИЯ", "СПЕЦНАБОР"]
const BACK := Rect2(25, 481, 160, 42)
var profile: Dictionary = {}
var tab := 0
var status := "БОЛТЫ ВЫДАЮТСЯ ПОСЛЕ ПОБЕДЫ НАД БОССАМИ"

func _ready() -> void:
    profile = Profile.load_profile()
    queue_redraw()

func save_purchase(before: Dictionary) -> bool:
    if Profile.save_profile(profile) != OK:
        profile = before
        status = "НЕ УДАЛОСЬ СОХРАНИТЬ ПОКУПКУ"
        queue_redraw()
        return false
    status = "ПОКУПКА СОХРАНЕНА"
    queue_redraw()
    return true

func try_weapon(index: int) -> bool:
    var before := profile.duplicate(true)
    if not Profile.buy_weapon(profile, index):
        status = "УЖЕ КУПЛЕНО ИЛИ НЕДОСТАТОЧНО БОЛТОВ"
        queue_redraw()
        return false
    return save_purchase(before)

func try_upgrade(key: String) -> bool:
    var before := profile.duplicate(true)
    if not Profile.purchase(profile, key):
        status = "МАКСИМАЛЬНЫЙ УРОВЕНЬ ИЛИ НЕДОСТАТОЧНО БОЛТОВ"
        queue_redraw()
        return false
    return save_purchase(before)

func try_buy(index: int) -> bool:
    if index < 0 or index >= KEYS.size(): return false
    return try_upgrade(KEYS[index])

func weapon_card(i: int) -> Rect2:
    return Rect2(35, 150 + i * 72, 890, 64)
func row_rect(i: int) -> Rect2:
    return Rect2(35, 150 + i * 60, 890, 53)
func row_button(i: int) -> Rect2:
    return Rect2(755, 156 + i * 60, 155, 40)
func tab_rect(i: int) -> Rect2:
    return Rect2(35 + i * 225, 99, 210, 39)

func _input(event: InputEvent) -> void:
    if (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and event.device != -1):
        var p: Vector2 = event.position * Vector2(960, 540) / get_viewport_rect().size
        if BACK.has_point(p):
            get_tree().change_scene_to_file("res://main.tscn")
            return
        for i in range(4):
            if tab_rect(i).has_point(p):
                tab = i
                queue_redraw()
                return
        if tab == 0:
            for i in range(4):
                if weapon_card(i).has_point(p): try_weapon(i); return
        elif tab == 1:
            for i in range(5):
                if row_button(i).has_point(p): try_upgrade("implant_" + Profile.IMPLANT_KEYS[i]); return
        elif tab == 2:
            for i in range(3):
                if row_button(i).has_point(p): try_buy(i); return
    elif event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_ESCAPE: get_tree().change_scene_to_file("res://main.tscn")
        elif event.keycode == KEY_LEFT: tab = (tab + 3) % 4; queue_redraw()
        elif event.keycode == KEY_RIGHT: tab = (tab + 1) % 4; queue_redraw()
        elif event.keycode >= KEY_1 and event.keycode <= KEY_5:
            var i: int = event.keycode - KEY_1
            if tab == 0 and i < 4: try_weapon(i)
            elif tab == 1 and i < 5: try_upgrade("implant_" + Profile.IMPLANT_KEYS[i])
            elif tab == 2 and i < 3: try_buy(i)

func label(value: String, pos: Vector2, size: int, color: Color = Color.WHITE) -> void:
    draw_string(Localizer.font(FONT), pos, Localizer.translate(value), HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
func panel(rect: Rect2, color: Color, border: Color, radius: int = 8) -> void:
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.border_color = border
    style.set_border_width_all(1)
    style.set_corner_radius_all(radius)
    draw_style_box(style, rect)
func item_icon(index: int, rect: Rect2) -> void:
    var size := Vector2(ITEM_ART.get_width() / 3.0, ITEM_ART.get_height() / 3.0)
    var src := Rect2(Vector2((index % 3) * size.x, int(index / 3) * size.y), size)
    draw_texture_rect_region(ITEM_ART, rect, src)

func _draw() -> void:
    draw_texture_rect(MENU_BG, Rect2(0, 0, 960, 540), false)
    draw_rect(Rect2(0, 0, 960, 540), Color(0.01, 0.02, 0.03, 0.82))
    panel(Rect2(15, 12, 930, 516), Color("101f29", 0.94), Color("98795d"), 14)
    label("МАСТЕРСКАЯ БОЛТОВ", Vector2(35, 57), 28, Color("f3c99c"))
    label("БОЛТЫ: %d" % int(profile.get("bolts", 0)), Vector2(735, 55), 23, Color("8de4d7"))
    draw_line(Vector2(35, 72), Vector2(925, 72), Color("92755c"), 1)
    label("УСИЛЕНИЯ — В БЕСКОНЕЧНОМ РЕЖИМЕ" if tab == 2 else "ИМПЛАНТЫ РАБОТАЮТ В ОБОИХ РЕЖИМАХ", Vector2(35, 91), 11, Color("9ab8b4"))
    for i in range(4):
        panel(tab_rect(i), Color("405d5e") if tab == i else Color("192f38"), Color("d8aa7b") if tab == i else Color("49666a"))
        label(TABS[i], tab_rect(i).position + Vector2(12, 26), 17, Color("f1d1ae"))
    if tab == 0:
        for i in range(4):
            var card := weapon_card(i)
            var owned := bool(profile.get("weapon_" + Profile.WEAPON_KEYS[i], false))
            panel(card, Color("1c343a", 0.96), Color("b9936d"))
            item_icon(i, Rect2(card.position + Vector2(8, 4), Vector2(112, 56)))
            label(WEAPON_NAMES[i], card.position + Vector2(135, 24), 17, Color("ead2b9"))
            label("УРОН: %d  •  %s" % [[10, 25, 5, 5][i], WEAPON_INFO[i]], card.position + Vector2(135, 47), 13, Color("a8c8c4"))
            panel(Rect2(card.position + Vector2(720, 10), Vector2(155, 44)), Color("355d57") if not owned else Color("354445"), Color("d1ad83"))
            label("КУПЛЕНО" if owned else "КУПИТЬ • %d" % Profile.WEAPON_PRICES[i], card.position + Vector2(730, 37), 14, Color("f1d5aa"))
        label("ГАЕЧНЫЙ КЛЮЧ ДОСТУПЕН БЕСПЛАТНО", Vector2(35, 458), 14, Color("a9c5be"))
    elif tab == 1 or tab == 2:
        var count := 5 if tab == 1 else 3
        for i in range(count):
            var key: String = "implant_" + Profile.IMPLANT_KEYS[i] if tab == 1 else KEYS[i]
            var level := int(profile.get(key, 0))
            panel(row_rect(i), Color("1c343a"), Color("54716d"))
            if tab == 1: item_icon(i + 4, Rect2(43, 153 + i * 60, 70, 47))
            var text_x := 120.0 if tab == 1 else 50.0
            label(IMPLANT_NAMES[i] if tab == 1 else NAMES[i], Vector2(text_x, 170 + i * 60), 16, Color("eed2b5"))
            label(IMPLANT_INFO[i] if tab == 1 else DESCRIPTIONS[i], Vector2(text_x, 190 + i * 60), 12, Color("a9c5be"))
            label("%d/3" % level, Vector2(692, 184 + i * 60), 17, Color("8de4d7"))
            panel(row_button(i), Color("355d57") if level < 3 else Color("354445"), Color("c1a17c"))
            label("МАКС." if level >= 3 else "УЛУЧШИТЬ • %d" % Profile.cost(level), Vector2(766, 181 + i * 60), 14, Color("f1d5aa"))
    else:
        panel(Rect2(35, 165, 890, 240), Color("1c343a", 0.88), Color("a7815f"), 12)
        label("СПЕЦНАБОР", Vector2(63, 214), 26, Color("edc69a"))
    label(status, Vector2(205, 505), 12, Color("b5d3c9"))
    panel(BACK, Color("35535a"), Color("c4a07b"))
    label("← В МЕНЮ", BACK.position + Vector2(15, 27), 17)
