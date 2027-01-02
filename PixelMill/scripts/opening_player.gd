extends Node2D
## A reviewable first-scene demo; other story scenes remain unchanged.
signal completed(skipped: bool)
const OpeningStage = preload("res://scripts/opening_demo.gd")
const FONT = preload("res://fonts/OpenSans-CondBold.ttf")
const RAIN = preload("res://audio/story_rain_86.ogg")
const STEP = preload("res://audio/opening_step_86.ogg")
const DOOR_CREAK = preload("res://audio/opening_door_creak_89.ogg")
const DURATION := 18.0
var timeline := 0.0
var paused := false
var finishing := false
var previous_time := 0.0
var previous_step := -1
var player: AnimationPlayer
var ambience: AudioStreamPlayer
var opening_viewport: SubViewport
var opening_stage: Node2D

func _ready() -> void:
    player = AnimationPlayer.new()
    add_child(player)
    ambience = AudioStreamPlayer.new()
    ambience.volume_db = -22.0
    ambience.bus = "Effects"
    add_child(ambience)
    opening_viewport = SubViewport.new()
    opening_viewport.size = Vector2i(480, 270)
    opening_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
    add_child(opening_viewport)
    opening_stage = OpeningStage.new()
    opening_viewport.add_child(opening_stage)
    texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    hide()

func begin() -> void:
    timeline = 0.0; paused = false; finishing = false; previous_time = 0.0; previous_step = -1
    opening_stage.time = 0.0
    opening_stage.effect_quality = get_parent().options.quality
    opening_stage.effect_intensity = get_parent().options.intensity / 100.0
    opening_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    show()
    player.stop(); player.speed_scale = 1.0
    if player.has_animation_library(""): player.remove_animation_library("")
    var animation := Animation.new()
    animation.length = DURATION
    var track := animation.add_track(Animation.TYPE_VALUE)
    animation.track_set_path(track, NodePath(".:timeline"))
    animation.track_insert_key(track, 0.0, 0.0)
    animation.track_insert_key(track, DURATION, DURATION)
    var library := AnimationLibrary.new()
    library.add_animation("opening", animation)
    player.add_animation_library("", library)
    if not player.animation_finished.is_connected(_on_animation_finished): player.animation_finished.connect(_on_animation_finished)
    player.play("opening")
    ambience.stream = RAIN
    ambience.stream.loop = true
    ambience.stream_paused = false
    ambience.play()
    queue_redraw()

func _on_animation_finished(_animation: StringName) -> void:
    finish(false)

func finish(skipped: bool) -> void:
    if finishing: return
    finishing = true
    player.stop(); ambience.stop()
    opening_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
    hide()
    completed.emit(skipped)

func toggle_pause() -> void:
    paused = not paused
    player.speed_scale = 0.0 if paused else 1.0
    ambience.stream_paused = paused
    queue_redraw()

func _process(_delta: float) -> void:
    if not visible or paused: return
    opening_stage.time = timeline
    opening_stage.queue_redraw()
    var moving := timeline < 4.0 or (timeline >= 13.7 and timeline < 16.5)
    var step := int(timeline * 3.0)
    if moving and step != previous_step:
        get_parent().play_sfx(STEP)
        previous_step = step
    if previous_time < 5.1 and timeline >= 5.1: get_parent().play_sfx(get_parent().sfx_hit)
    if previous_time < 10.95 and timeline >= 10.95: get_parent().play_sfx(DOOR_CREAK)
    if previous_time < 16.8 and timeline >= 16.8: get_parent().play_sfx(get_parent().sfx_hit)
    previous_time = timeline
    queue_redraw()

func text_at(value: String, at: Vector2, size: int, color: Color = Color.WHITE) -> void:
    draw_string(Localizer.font(FONT), at, Localizer.translate(value), HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func _draw() -> void:
    if not visible: return
    draw_texture_rect(opening_viewport.get_texture(), Rect2(0, 0, 960, 540), false)
    draw_rect(Rect2(0, 470, 960, 70), Color(0.02, 0.03, 0.06, 0.9))
    var line := "Слухи о заводе привели меня сюда." if timeline < 5.1 else "Что это было?.." if timeline < 9.2 else "Надо увидеть, что внутри." if timeline < 16.7 else "Дверь закрылась за мной."
    text_at(line, Vector2(32, 508), 22, Color("f0eee9"))
    draw_rect(Rect2(760, 8, 86, 32), Color(0.08, 0.16, 0.19, 0.9))
    text_at("ПАУЗА" if not paused else "ИГРАТЬ", Vector2(768, 30), 15)
    draw_rect(Rect2(850, 8, 103, 32), Color(0.08, 0.16, 0.19, 0.9))
    text_at("ПРОПУСТИТЬ", Vector2(855, 30), 13)
    if paused:
        draw_rect(Rect2(0, 43, 960, 427), Color(0, 0, 0, 0.55))
        text_at("ПАУЗА", Vector2(440, 215), 30, Color("f5d5ae"))
