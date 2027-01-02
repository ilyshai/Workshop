extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var loc = root.get_node("Localizer")
    assert(loc.overlay.visible, "First launch must ask for language")
    assert(loc.translations.size() > 150)
    loc.overlay.notification(CanvasItem.NOTIFICATION_DRAW)
    loc.choose(1)
    assert(not loc.overlay.visible and loc.language == "en")
    assert(loc.translate("БОЛТЫ: 5") == "BOLTS: 5")
    assert(loc.translate("СЮЖЕТ") == "STORY")
    var cfg := ConfigFile.new()
    assert(cfg.load(loc.SAVE_PATH) == OK and cfg.get_value("language", "code") == "en")
    loc.open_picker()
    assert(loc.overlay.visible)
    loc.choose(2)
    assert(loc.translate("БОЛТЫ: 5") == "螺栓: 5")
    assert(loc.translate("СЮЖЕТ") == "剧情模式")
    assert(loc.font(ThemeDB.fallback_font).has_char(0x5267))
    loc.choose(0)
    assert(loc.translate("СЮЖЕТ") == "СЮЖЕТ")
    var game = load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    for lang in ["ru", "en", "zh"]:
        loc.language = lang
        game.notification(CanvasItem.NOTIFICATION_DRAW)
        game.mode = "settings"
        game.notification(CanvasItem.NOTIFICATION_DRAW)
        game.mode = "menu"
    game.queue_free()
    print("PASS: first launch, three languages, saving, switching, Chinese glyphs, menu drawing")
    quit()
