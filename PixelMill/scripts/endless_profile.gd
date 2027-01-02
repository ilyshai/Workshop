extends RefCounted
## The shop shares its persisted bolts, inventory and bonuses across runs.
const PATH := "user://deadworkshop_endless_profile.cfg"
const MAX_LEVEL := 3
const UPGRADE_KEYS := ["health", "damage", "supplies"]
const IMPLANT_KEYS := ["back", "eyes", "legs", "arm", "neck"]
const WEAPON_KEYS := ["blade", "hammer", "fists", "disc"]
const WEAPON_PRICES := [30, 50, 75, 100]
static func load_profile() -> Dictionary:
    var config := ConfigFile.new()
    var result := {"bolts": 0, "health": 0, "damage": 0, "supplies": 0, "best_room": 0}
    var exists := config.load(PATH) == OK
    # This test build grants one million once, keeping existing purchases.
    if not bool(config.get_value("profile", "million_granted", false)):
        config.set_value("profile", "bolts", 1000000)
        config.set_value("profile", "million_granted", true)
        if config.save(PATH) != OK:
            push_warning("Could not save the one-time test grant")
        exists = true
    if exists:
        result.bolts = maxi(0, int(config.get_value("profile", "bolts", 0)))
        result.best_room = maxi(0, int(config.get_value("profile", "best_room", 0)))
    for key in UPGRADE_KEYS:
        result[key] = clampi(int(config.get_value("upgrades", key, 0)), 0, MAX_LEVEL) if exists else 0
    for key in IMPLANT_KEYS:
        result["implant_" + key] = clampi(int(config.get_value("implants", key, 0)), 0, MAX_LEVEL) if exists else 0
    for key in WEAPON_KEYS:
        result["weapon_" + key] = bool(config.get_value("weapons", key, false)) if exists else false
    return result
static func save_profile(profile: Dictionary) -> Error:
    var config := ConfigFile.new()
    config.load(PATH)
    config.set_value("profile", "bolts", maxi(0, int(profile.get("bolts", 0))))
    config.set_value("profile", "best_room", maxi(0, int(profile.get("best_room", 0))))
    for key in UPGRADE_KEYS:
        config.set_value("upgrades", key, clampi(int(profile.get(key, 0)), 0, MAX_LEVEL))
    for key in IMPLANT_KEYS:
        config.set_value("implants", key, clampi(int(profile.get("implant_" + key, 0)), 0, MAX_LEVEL))
    for key in WEAPON_KEYS:
        config.set_value("weapons", key, bool(profile.get("weapon_" + key, false)))
    return config.save(PATH)
static func cost(level: int) -> int:
    return 5 * (level + 1)
static func purchase(profile: Dictionary, key: String) -> bool:
    if key not in UPGRADE_KEYS and not (key.begins_with("implant_") and key.trim_prefix("implant_") in IMPLANT_KEYS): return false
    var level := int(profile.get(key, 0))
    if level < 0 or level >= MAX_LEVEL: return false
    var price := cost(level)
    if int(profile.get("bolts", 0)) < price: return false
    profile["bolts"] = int(profile["bolts"]) - price
    profile[key] = level + 1
    return true
static func buy_weapon(profile: Dictionary, index: int) -> bool:
    if index < 0 or index >= WEAPON_KEYS.size(): return false
    var key: String = "weapon_" + WEAPON_KEYS[index]
    var price: int = WEAPON_PRICES[index]
    if bool(profile.get(key, false)) or int(profile.get("bolts", 0)) < price: return false
    profile["bolts"] = int(profile["bolts"]) - price
    profile[key] = true
    return true
static func owns_weapon(profile: Dictionary, index: int) -> bool:
    if index < 0: return true
    var slot: int = [0, 1, 2, -1, 3][index] if index < 5 else -1
    return slot >= 0 and bool(profile.get("weapon_" + WEAPON_KEYS[slot], false))
