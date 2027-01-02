extends SceneTree
const Special = preload("res://scripts/factory_specials.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
    var game = load("res://tests/special_probe.gd").new()
    root.add_child(game)
    var special = Special.new()
    var drill := {"type": 0, "x": 550.0, "cooldown": 0.0}
    special.update_robot(game, drill, 0.01)
    assert(special.is_hidden(drill) and not special.can_damage(drill))
    special.update_robot(game, drill, 1.4)
    assert(not special.is_hidden(drill) and game.hits.size() == 1)
    game.hits.clear()
    var saw := {"type": 1, "x": 550.0, "cooldown": 0.0}
    special.update_robot(game, saw, 0.01)
    special.update_robot(game, saw, 0.6)
    assert(game.hits == [13])
    var loader := {"type": 2, "x": 550.0, "cooldown": 1.0}
    special.update_robot(game, loader, 0.1)
    assert(float(loader.x) > 550)
    loader.cooldown = 0
    special.update_robot(game, loader, 0.01)
    special.update_robot(game, loader, 1.0)
    assert(special.boxes.size() == 3)
    special.boxes.clear()
    var piston := {"type": 3, "x": 550.0, "cooldown": 0.0}
    special.update_robot(game, piston, 0.01)
    special.update_robot(game, piston, 0.9)
    assert(special.clouds.size() == 1)
    game.hits.clear()
    special.update_effects(game, 0.1)
    assert(game.hits == [5])
    game.hits.clear()
    game.hero.x = 100
    special.update_effects(game, 1.2)
    assert(game.hits.is_empty())
    game.hero.x = 500
    var welder := {"type": 4, "x": 550.0, "cooldown": 0.0}
    special.update_robot(game, welder, 0.01)
    special.update_robot(game, welder, 7.49)
    assert(game.hits.is_empty())
    special.update_robot(game, welder, 0.02)
    assert(game.hits == [100])
    game.hits.clear()
    var riveter := {"type": 7, "x": 550.0, "cooldown": 0.0}
    special.update_robot(game, riveter, 0.01)
    special.update_robot(game, riveter, 0.7)
    assert(riveter.attached and not special.can_damage(riveter))
    special.update_robot(game, riveter, 2.0)
    assert(game.hits == [10])
    special.block_pressed(game)
    assert(not riveter.attached and special.can_damage(riveter) and riveter.stun == 5.0)
    special.update_robot(game, riveter, 4.9)
    assert(float(riveter.stun) > 0)
    var beetle := {"type": 8, "x": 600.0, "cooldown": 2.0}
    var x_before: float = game.hero.x
    special.update_robot(game, beetle, 0.5)
    assert(game.hero.x > x_before)
    print("PASS: drill, saw, boxes, smoke, 7.5s welder, riveter block, magnetic pull")
    game.queue_free()
    quit()
