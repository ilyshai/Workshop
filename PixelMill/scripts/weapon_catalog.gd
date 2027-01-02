extends RefCounted
## Pure data: these values describe intended attacks and do not apply damage.
## Units: world pixels, seconds and the existing integer enemy-health scale.
const WEAPONS: Array[Dictionary] = [
    {
        "id": "arm_blade", "name": "Клинок руки",
        "description": "Быстрый клинок, выходящий из кибер-руки.",
        "damage": 10, "duration": 0.28, "reach": 100.0,
        "special_name": "Пронзающий выпад", "special_type": "thrust",
        "special_description": "Сфокусированный удар перед героем.",
        "special_damage": 20, "special_range": 145.0, "special_radius": 0.0,
        "special_cooldown": 2.4, "stagger_seconds": 0.15,
    },
    {
        "id": "hammer", "name": "Ударный молот",
        "description": "Медленный тяжёлый удар с широким замахом.",
        "damage": 25, "duration": 0.52, "reach": 88.0,
        "special_name": "Сотрясение", "special_type": "area",
        "special_description": "Удар по противникам вокруг героя.",
        "special_damage": 50, "special_range": 0.0, "special_radius": 150.0,
        "special_cooldown": 4.2, "stagger_seconds": 0.35,
    },
    {
        "id": "cyber_fists", "name": "Кибер-кулаки",
        "description": "Близкая дистанция и быстрая серия ударов.",
        "damage": 5, "duration": 0.07666667, "reach": 68.0,
        "special_name": "Серия приводов", "special_type": "flurry",
        "special_description": "Мощный завершающий удар вблизи.",
        "special_damage": 10, "special_range": 78.0, "special_radius": 0.0,
        "special_cooldown": 2.8, "stagger_seconds": 0.25,
    },
    {"id": "removed", "name": ""}, # Reserved for old save IDs.
    {
        "id": "magnetic_disc", "name": "Магнитный диск",
        "description": "Диск притягивает врагов и усиливает попадание за каждого.",
        "damage": 5, "duration": 0.37, "reach": 320.0,
        "special_name": "Усиленный бросок", "special_type": "projectile",
        "special_description": "Заряженный бросок летит дальше и сильнее.",
        "special_damage": 10, "special_range": 320.0, "special_radius": 0.0,
        "special_cooldown": 4.5, "stagger_seconds": 0.30,
    },
]

static func count() -> int:
    return 4

static func active_indices() -> Array[int]:
    return [0, 1, 2, 4]

static func get_weapon(index: int) -> Dictionary:
    ## Return a copy so callers cannot change shared catalog data.
    if index == 3 or index < 0 or index >= WEAPONS.size():
        return {}
    return WEAPONS[index].duplicate(true)

static func index_of(id: String) -> int:
    for i in WEAPONS.size():
        if i != 3 and WEAPONS[i]["id"] == id:
            return i
    return -1
