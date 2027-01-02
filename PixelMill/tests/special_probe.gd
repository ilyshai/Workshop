extends Node
var hero := Vector2(500, 400)
var FLOOR := 400.0
var W := 960.0
var enemy_x := 550.0
var health := 100
var room_revision := 0
var mode := "play"
var hits: Array[int] = []
func incoming_damage_value() -> int: return 10
func apply_damage(_source: float, amount: int = -1, _ignore_guard: bool = false) -> void:
    hits.append(10 if amount < 0 else amount)
