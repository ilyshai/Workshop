extends SceneTree
class BackdropView extends Node2D:
    const Yard = preload("res://scripts/yard_backdrop_104.gd")
    func _draw() -> void:
        Yard.draw(self, 2.0, 480.0)
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var view := BackdropView.new()
    view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    root.add_child(view)
    root.get_node("Localizer").overlay.hide()
    await process_frame; await process_frame; await process_frame
    var image := root.get_texture().get_image()
    image.get_region(Rect2i(0, 0, 960, 334)).save_png("/workspace/DeadWorkshop_10_4_background.png")
    view.queue_free(); await process_frame; quit()
