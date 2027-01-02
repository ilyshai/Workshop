extends RefCounted
const PATH := "user://deadworkshop_settings.cfg"
const RESOLUTIONS := [Vector2i(960, 540), Vector2i(1280, 720), Vector2i(1600, 900)]
var quality := 1
var intensity := 100
var master := 100
var music := 100
var effects := 100
var fullscreen := false
var resolution := 0
var difficulty := -1
var tutorials := -1

func load_options() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(PATH) != OK: return
    quality = clampi(int(cfg.get_value("graphics", "quality", 1)), 0, 2)
    intensity = clampi(int(cfg.get_value("graphics", "intensity", 100)), 0, 100)
    fullscreen = bool(cfg.get_value("graphics", "fullscreen", false))
    resolution = clampi(int(cfg.get_value("graphics", "resolution", 0)), 0, RESOLUTIONS.size() - 1)
    master = clampi(int(cfg.get_value("audio", "master", 100)), 0, 100)
    music = clampi(int(cfg.get_value("audio", "music", 100)), 0, 100)
    effects = clampi(int(cfg.get_value("audio", "effects", 100)), 0, 100)
    difficulty = clampi(int(cfg.get_value("gameplay", "difficulty", -1)), -1, 2)
    tutorials = clampi(int(cfg.get_value("gameplay", "tutorials", -1)), -1, 1)

func save_options() -> Error:
    var cfg := ConfigFile.new()
    cfg.set_value("graphics", "quality", quality)
    cfg.set_value("graphics", "intensity", intensity)
    cfg.set_value("graphics", "fullscreen", fullscreen)
    cfg.set_value("graphics", "resolution", resolution)
    cfg.set_value("audio", "master", master)
    cfg.set_value("audio", "music", music)
    cfg.set_value("audio", "effects", effects)
    cfg.set_value("gameplay", "difficulty", difficulty)
    cfg.set_value("gameplay", "tutorials", tutorials)
    return cfg.save(PATH)

func apply_audio() -> void:
    for name in ["Music", "Effects"]:
        if AudioServer.get_bus_index(name) < 0:
            AudioServer.add_bus()
            AudioServer.set_bus_name(AudioServer.bus_count - 1, name)
    for pair in [["Master", master], ["Music", music], ["Effects", effects]]:
        var index := AudioServer.get_bus_index(pair[0])
        AudioServer.set_bus_volume_db(index, linear_to_db(maxf(0.001, float(pair[1]) / 100.0)))
        AudioServer.set_bus_mute(index, int(pair[1]) == 0)

func apply_window() -> void:
    if OS.has_feature("mobile") or DisplayServer.get_name() == "headless": return
    DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
    if not fullscreen: DisplayServer.window_set_size(RESOLUTIONS[resolution])
