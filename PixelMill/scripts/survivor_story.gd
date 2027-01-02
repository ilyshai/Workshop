extends RefCounted
const CHAIR_FRONT: Texture2D = preload("res://art/chair_front_frames.png")
const CHAIR_FRAMES: Texture2D = preload("res://art/chair_frames.png")
static var CHAIR_HERO: Texture2D = preload("res://scripts/sprite_bank.gd").sprite(preload("res://art/chair_hero_frames.png"), true)
const ENDING_ART: Texture2D = preload("res://art/pixel_menu_reflection.png")
const LOCATIONS = preload("res://scripts/cinematic_backdrops.gd")
const CHAPTERS := ["ЦЕНА ЛЮБОПЫТСТВА", "ТЯЖЕСТЬ СТАЛИ", "СЛОМАННЫЙ СТАНОК", "ЧУЖОЙ ГОЛОС", "ПОСЛЕДНИЙ ПУТЬ"]
const DIALOGUE := [
    ["Волк повержен. Обе руки потеряны в бою.", "Его механизмы ещё целы. Станок сможет помочь.", "Пальцы из стали соединяются с моими нервами.", "Я снова могу держать ключ. Но сила внутри ослабла."],
    ["Клешни скорпиона повредили мне спину.", "Среди обломков нашёлся уцелевший каркас.", "Станок крепит его вдоль позвоночника.", "Я могу двигаться. Почему же мне всё тяжелее думать?"],
    ["Медведь оставил меня без ног ниже колен.", "Я дополз до станка, но тот заклинил.", "Он впрыснул жидкость. Часы боли и тысячи разрядов.", "Второй станок сделал ноги. Тело дрожит, руки немеют."],
    ["После дракона импланты едва меня слушаются.", "В его корпусе осталась оптическая система.", "Станок соединяет линзы с моими глазами.", "Я слышу голос. Он похож на мой, но я молчу."],
    ["Олень замер. Путь наружу наконец открыт.", "В его теле остался нервный усилитель.", "Станок подключает его. Мысли становятся чужими.", "Кто-то другой уже ведёт меня к выходу."]
]
const DETAILS := [
    ["Печной волк • цена победы", "Детали робота • обыск завершён", "Станок • создание рук", "Кибер-руки установлены"],
    ["Кран-скорпион • травма спины", "Детали робота • обыск завершён", "Станок • каркас позвоночника", "Кибер-спина установлена"],
    ["Медведь • потеря ног", "Сломанный станок • укол", "Электролит • несколько часов", "Второй станок • кибер-ноги"],
    ["Дракон • потеря контроля", "Детали робота • оптика", "Станок • подключение глаз", "Кибер-глаза установлены"],
    ["Стальной олень • последняя схватка", "Детали робота • усилитель", "Станок • подключение шеи", "Путь наружу"]
]

static func draw_prologue(c: CanvasItem, step: int, time: float) -> void:
    var beat := clampi(step, 0, 3)
    LOCATIONS.draw(c, 0, 0, time)
    c.draw_rect(Rect2(0, 0, 960, 540), Color(0.01, 0.02, 0.03, 0.74))
    c.draw_rect(Rect2(0, 400, 960, 140), Color("0c1521"))
    c.txt("МЁРТВЫЙ ЦЕХ  /  НАЧАЛО", Vector2(36, 60), 20, Color("e6ae70"))
    c.txt("ЗАКРЫТЫЙ ЗАВОД", Vector2(36, 125), 32, Color("f0dfc6"))
    var lines := ["Я люблю заброшки. Однажды я услышал о заводе роботов.", "Ворота были заперты, но я нашёл путь внутрь.", "Машины напали. Я испугался и хотел уйти.", "Но странная сила манила меня дальше, в глубину цеха."]
    c.txt(lines[beat], Vector2(34, 462), 20, Color("edf0ee"))
    c.txt("КАСАНИЕ / ENTER — ДАЛЬШЕ  •  %d/4" % (beat + 1), Vector2(558, 518), 14, Color("a3b2bf"))

static func portrait(c: CanvasItem, texture: Texture2D, row: int, bounds: Rect2, alpha: float = 1.0) -> void:
    var size := Vector2(float(texture.get_width()) / 2.0, float(texture.get_height()))
    c.draw_texture_rect_region(texture, bounds, Rect2(Vector2(row * size.x, 0), size), Color(1, 1, 1, alpha))

# Eight authored poses and four chair drawings; this is a prototype shot.
static func draw_chair_front_prototype(c: CanvasItem, time: float) -> void:
    # Generated draft poses: eyes and expressions, not independent machinery.
    var frame := 0
    if time >= 4.8: frame = 5
    elif time >= 4.2: frame = 4
    elif time >= 3.7: frame = 3
    elif time >= 3.1: frame = 2
    elif time >= 2.6 and time < 2.8: frame = 1
    var frame_width := CHAIR_FRONT.get_width() / 6.0
    var scene_height := 440.0
    var scene_width := frame_width * scene_height / CHAIR_FRONT.get_height()
    c.draw_texture_rect_region(CHAIR_FRONT, Rect2(700 - scene_width * 0.5, -25, scene_width, scene_height), Rect2(frame * frame_width, 0, frame_width, CHAIR_FRONT.get_height()))

static func draw_chair_prototype(c: CanvasItem, time: float) -> void:
    var hero_frame := clampi(int(maxf(0.0, time - 0.45) * 1.65), 0, 7)
    var chair_frame := clampi(int(maxf(0.0, time - 3.1) * 1.4), 0, 3)
    var chair_size := Vector2(330, 440)
    c.draw_texture_rect_region(CHAIR_FRAMES, Rect2(Vector2(550, -22), chair_size), Rect2(chair_frame * CHAIR_FRAMES.get_width() / 4.0, 0, CHAIR_FRAMES.get_width() / 4.0, CHAIR_FRAMES.get_height()))
    var lift: float = [0.0, 0.0, 0.0, 0.0, 8.0, 32.0, 40.0, 45.0][hero_frame]
    var edges := [0, 260, 520, 775, 1050, 1320, 1592, 1850, 2172]
    var source_width: float = edges[hero_frame + 1] - edges[hero_frame]
    var target_width := source_width * 440.0 / CHAIR_HERO.get_height()
    c.draw_texture_rect_region(CHAIR_HERO, Rect2(702 - target_width * 0.5, -22 - lift, target_width, 440), Rect2(edges[hero_frame], 0, source_width, CHAIR_HERO.get_height()))

static func draw(c: CanvasItem, texture: Texture2D, boss: int, step: int, time: float, ending: bool, upgrades: int) -> void:
    var chapter := clampi(boss, 0, 4)
    var beat := clampi(step, 0, 3)
    var progress := clampf(time / 5.5, 0.0, 1.0)
    var accent: Color = LOCATIONS.ACCENTS[chapter]
    if ending:
        c.draw_texture_rect(ENDING_ART, Rect2(0, 0, 960, 540), false)
    else:
        LOCATIONS.draw(c, chapter, chapter * 10 + 9, time)
    c.draw_rect(Rect2(0, 0, 960, 540), Color(0.015, 0.025, 0.045, 0.28 if ending else 0.58))
    if not ending:
        # Subtle sparks give the installation shots a sense of movement.
        for i in range(12):
            var x := fposmod(float(i * 73 + chapter * 31) + time * (9.0 + i % 3 * 3.0), 960.0)
            var y := 380.0 - fposmod(float(i * 43) + time * (14.0 + i % 4 * 3.0), 320.0)
            c.draw_circle(Vector2(x, y), 1.0 if i % 3 else 1.7, Color(accent, 0.14 + 0.12 * absf(sin(time * 2.0 + i))))
    if ending:
        for i in range(48):
            var x := fposmod(float(i * 89) + time * 57, 1000)
            var y := fposmod(float(i * 61) + time * 150, 405)
            c.draw_line(Vector2(x, y), Vector2(x - 7, y + 18), Color(0.62, 0.80, 0.95, 0.35), 1)
        for ripple in range(3):
            var radius := 25.0 + fposmod(time * 18.0 + ripple * 24.0, 70.0)
            c.draw_arc(Vector2(480, 390), radius, 0, TAU, 48, Color(0.5, 0.8, 1, 0.22 * (1.0 - radius / 100.0)), 1.5)
        if beat == 3:
            # An unknown figure steps out of the shadows; the face stays hidden.
            c.draw_rect(Rect2(813, 68, 115, 342), Color(0.015, 0.025, 0.035, 0.76))
            c.draw_circle(Vector2(863, 172), 26, Color("111c25"))
            c.draw_colored_polygon(PackedVector2Array([Vector2(831, 199), Vector2(895, 199), Vector2(919, 408), Vector2(810, 408)]), Color("101b24"))
            c.draw_line(Vector2(863, 152), Vector2(863, 193), Color("4c5051"), 2.0)
    # Moving portrait and light: the same face and outfit used in gameplay.
    var bounds := Rect2(566 - progress * 12, 41 - progress * 5, 289 + progress * 9, 385 + progress * 12)
    var cyborg: int = 1 if upgrades > 0 or beat >= 3 or ending else 0
    if not ending and chapter == 1 and beat == 2:
        if time < 2.2:
            draw_chair_prototype(c, time)
        else:
            draw_chair_front_prototype(c, time)
        var transition := maxf(0.0, 1.0 - absf(time - 2.2) / 0.23)
        if transition > 0.0: c.draw_rect(Rect2(530, 39, 360, 372), Color(0.01, 0.015, 0.02, transition))
    elif not ending:
        portrait(c, texture, 0, bounds)
        var modules := mini(5, upgrades + (1 if beat == 3 else 0))
        var pieces := [Rect2(0, 0.30, 0.43, 0.60), Rect2(0, 0.30, 1, 0.45), Rect2(0.0, 0.75, 1, 0.25), Rect2(0.30, 0, 0.50, 0.30), Rect2(0.20, 0.15, 0.60, 0.25)]
        var half := float(texture.get_width()) / 2.0
        var height := float(texture.get_height())
        for part in range(modules):
            var piece: Rect2 = pieces[part]
            var dest := Rect2(bounds.position + piece.position * bounds.size, piece.size * bounds.size)
            var source := Rect2(half + piece.position.x * half, piece.position.y * height, piece.size.x * half, piece.size.y * height)
            c.draw_texture_rect_region(texture, dest, source)
    if beat == 2 and not ending and chapter != 1:
        var scan_y := 55 + progress * 345
        c.draw_rect(Rect2(554, scan_y, 325, 2), Color(0.4, 0.9, 1, 0.7))
        c.draw_line(Vector2(556, 55), Vector2(556, 402), Color(accent, 0.28), 1)
        c.draw_line(Vector2(876, 55), Vector2(876, 402), Color(accent, 0.28), 1)
        c.draw_rect(Rect2(554, scan_y - 16, 325, 16), Color(0.4, 0.9, 1, 0.045))
    # Letterbox and restrained editorial layout; no text baked into artwork.
    c.draw_rect(Rect2(0, 0, 960, 39), Color("090f19"))
    c.draw_rect(Rect2(0, 411, 960, 129), Color("0c1521"))
    c.draw_line(Vector2(28, 411), Vector2(932, 411), Color(accent, 0.7), 1.5)
    c.txt("МЁРТВЫЙ ЦЕХ   /   " + ("ЭПИЛОГ" if ending else "ПРЕОБРАЖЕНИЕ %02d / 05" % (chapter + 1)), Vector2(28, 26), 14, Color("a3b2bf"))
    var heading: String = "ПО ТУ СТОРОНУ ВОРОТ" if ending else CHAPTERS[chapter]
    c.txt(heading, Vector2(35, 123), 27, Color("f0dfc6"))
    c.draw_line(Vector2(36, 144), Vector2(115, 144), accent, 3)
    var labels := ["ПОСЛЕ БОЯ", "НАХОДКА", "УСТАНОВКА", "НОВАЯ ЖИЗНЬ"]
    var end_labels := ["ТИШИНА", "ПУТЬ НАРУЖУ", "ЧЕЛОВЕК ВНУТРИ", "ГЛАВА ЗАВЕРШЕНА"]
    c.txt(end_labels[beat] if ending else labels[beat], Vector2(36, 181), 17, accent)
    var detail: String = "Дождь у ворот • конец первой главы" if ending else DETAILS[chapter][beat]
    c.txt(detail, Vector2(36, 216), 16, Color("bac9d3"))
    # Individual modules remain readable even though both models share a silhouette.
    for i in range(5):
        var active: bool = ending or i < upgrades or (i == chapter and beat == 3)
        c.draw_rect(Rect2(36 + i * 76, 260, 62, 4), accent if active else Color("364453"))
    if beat == 2 and not ending:
        c.txt("СВЯЗЬ С МОДУЛЕМ  %03d%%" % int(progress * 100), Vector2(36, 304), 15, Color("8bd9df"))
    var end_lines := ["Тело дрожит. Внутри звучит мой голос: ты создал монстра.", "Кто-то другой ведёт меня наружу. Я могу только смотреть.", "Дождь. Отражение в луже. Чужая рука касается лица.", "Время веселиться. Из тени выходит незнакомец..."]
    var dialogue: String = end_lines[beat] if ending else DIALOGUE[chapter][beat]
    c.txt("ВЫЖИВШИЙ", Vector2(34, 444), 14, accent)
    var localized := Localizer.translate(dialogue)
    var visible := mini(localized.length(), int(time * 48.0))
    c.draw_multiline_string(Localizer.font(c.UI_FONT), Vector2(34, 472), localized.substr(0, visible), HORIZONTAL_ALIGNMENT_LEFT, 890, 19, 2, Color("edf0ee"))
    for i in range(4):
        c.draw_rect(Rect2(35 + i * 33, 510, 24, 3), accent if i <= beat else Color("364453"))
    c.txt("КАСАНИЕ / ENTER — ДАЛЬШЕ  •  %d/4" % (beat + 1), Vector2(558, 518), 14, Color("a3b2bf"))
    # Brief fade at each shot change, instead of abrupt still-image replacement.
    var fade := maxf(0.0, 1.0 - time / 0.32)
    if fade > 0:
        c.draw_rect(Rect2(0, 39, 960, 372), Color(0.02, 0.03, 0.05, fade))
