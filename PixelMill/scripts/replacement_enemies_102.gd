extends RefCounted
# Common atlas: four original designs, four authored frames per design.
static var ATLAS: Texture2D = preload("res://scripts/sprite_bank.gd").sprite(preload("res://art/enemies_new_102.png"), false)
const TYPES := [20, 21, 22, 23] # drone, dog, soldier, heavy
const ROW_Y := [30.0, 335.0, 567.0, 851.0]
const ROW_H := [196.0, 159.0, 217.0, 286.0]
const HEIGHT := [62.0, 72.0, 95.0, 125.0]

static func draw(c: CanvasItem, kind: int, frame: int, pos: Vector2, direction: float, hurt: float, windup: float, strike: float, death: float, world: Transform2D, time: float = 0.0) -> void:
    var row := clampi(kind - 20, 0, 3)
    var selected := 3 if death > 0.0 else 2 if windup > 0.0 or strike > 0.0 else clampi(frame, 0, 1)
    var width_src := ATLAS.get_width() / 4.0
    var src := Rect2(selected * width_src, ROW_Y[row], width_src, ROW_H[row])
    var height: float = HEIGHT[row]
    var width: float = height * width_src / ROW_H[row]
    var alpha := clampf(death / 0.55, 0.0, 1.0) if death > 0.0 else 1.0
    var side := signf(direction)
    var phase := sin(time * [2.8, 3.4, 2.2, 1.6][row])
    var tilt: float = side * (strike * [.062,.075,.04,.025][row] - windup * .035 - hurt * .03)
    var lift := 0.0
    var compression := 1.0
    if row == 0:
        lift = 3.0 * phase - 2.0 * windup
        tilt += side * phase * .02
    elif row == 1:
        compression += phase * .012 - .045 * windup
    elif row == 2:
        compression += phase * .009 - .018 * windup
    else:
        tilt *= .6
    var anchor := pos + Vector2(side * (strike * 3.0 - hurt * 2.0),lift)
    c.draw_ellipse_custom(pos + Vector2(0, 2), Vector2(width * .29, 4), Color(0, 0, 0, .3 * alpha))
    c.draw_set_transform_matrix(world * Transform2D(tilt, Vector2(side, compression), 0.0, anchor))
    var tint := Color(1.0, 0.67, 0.58, alpha) if hurt > 0.0 else Color(1, 1, 1, alpha)
    c.draw_texture_rect_region(ATLAS, Rect2(-width * 0.5, -height, width, height), src, tint)
    c.draw_set_transform_matrix(world)
