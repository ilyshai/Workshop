extends CanvasLayer

const INKS = ["3c4248","51433c","344638","203549","59393a"]
const LIGHTS = ["f8dfbe","ffdbb0","b2cfb7","8eaec7","fda265"]
var ink := ShaderMaterial.new()

func _ready():
    layer = 99
    var screen := ColorRect.new()
    screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
    screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ink.shader = preload("res://scripts/cartridge.gdshader")
    screen.material = ink
    add_child(screen)

func _process(_delta):
    var game = get_tree().current_scene
    if not game:
        game = get_tree().root.get_node_or_null("DeadWorkshop")
    var zone := 0
    var playing := false
    if game and game.has_method("sector_index"):
        zone = clampi(game.sector_index(),0,4)
        playing = game.mode == "play"
    ink.set_shader_parameter("shadow", Color(INKS[zone]))
    ink.set_shader_parameter("light_ink", Color(LIGHTS[zone]))
    ink.set_shader_parameter("playing", playing)
    ink.set_shader_parameter("wet_floor", zone==0)
