extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var shop = load("res://shop.tscn").instantiate()
    root.add_child(shop)
    root.get_node("Localizer").overlay.hide()
    for i in range(8): await process_frame
    root.get_texture().get_image().save_png("/tmp/dw71-shop.png")
    quit()
