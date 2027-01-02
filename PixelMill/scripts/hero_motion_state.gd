extends RefCounted
## Visual state only. Never changes movement, facing, collision or combat.
enum State { IDLE, START_WALK, WALK, STOP_WALK, TURN, INTERACT, AIR, ACTION }
var current: State = State.IDLE
var age := 0.0
var idle_time := 0.0
var distance := 0.0
var last_facing := 1
var turn_remaining := 0.0
var interaction_remaining := 0.0

func reset(new_facing: int = 1) -> void:
    current = State.IDLE; age = 0.0; idle_time = 0.0; distance = 0.0
    last_facing = new_facing; turn_remaining = 0.0; interaction_remaining = 0.0

func interact() -> void:
    interaction_remaining = 0.20

func advance(delta: float, actual_distance: float, speed: float, facing: int, grounded: bool, action: bool) -> void:
    var dt := maxf(delta, 0.0)
    turn_remaining = maxf(0.0, turn_remaining - dt)
    interaction_remaining = maxf(0.0, interaction_remaining - dt)
    if facing != last_facing:
        if grounded and not action: turn_remaining = 0.12
        last_facing = facing
    if grounded and not action:
        distance += absf(actual_distance)
    var moving := grounded and absf(actual_distance) > 0.001 and absf(speed) > 12.0
    var next := current
    if action: next = State.ACTION
    elif not grounded: next = State.AIR
    elif turn_remaining > 0.0: next = State.TURN
    elif interaction_remaining > 0.0 and not moving: next = State.INTERACT
    elif moving:
        if current not in [State.START_WALK, State.WALK]: next = State.START_WALK
        elif current == State.START_WALK and age >= 0.10: next = State.WALK
    elif current in [State.START_WALK, State.WALK, State.TURN]: next = State.STOP_WALK
    elif current == State.STOP_WALK and age < 0.12: next = State.STOP_WALK
    else: next = State.IDLE
    if next != current:
        current = next
        age = 0.0
    else:
        age += dt
    if current == State.IDLE: idle_time += dt
    else: idle_time = 0.0

func is_gait() -> bool:
    return current in [State.START_WALK, State.WALK, State.STOP_WALK, State.TURN]

func gait_opacity() -> float:
    match current:
        State.START_WALK: return clampf(age / 0.10, 0.0, 1.0)
        State.STOP_WALK: return 1.0 - clampf(age / 0.12, 0.0, 1.0)
        State.TURN: return 0.45
        State.WALK: return 1.0
        _: return 0.0
