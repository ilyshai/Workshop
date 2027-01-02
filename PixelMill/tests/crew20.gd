extends SceneTree
func _initialize(): call_deferred("run")
func run():
    var g = load("res://main.tscn").instantiate()
    root.add_child(g)
    await process_frame
    g.start_game(true)
    g.cinematics.finish(true)
    g.set_physics_process(false)
    var seen = {}
    for i in range(50):
        g.room=i
        g.enter_room()
        if g.boss_active: continue
        seen[g.enemy_type]=true
        g.hero=Vector2(470,g.FLOOR)
        g.enemy_x=540
        g.enemy_attack_cooldown=0
        for j in range(100): g.update_regular_enemy(.02)
    assert(seen.size()==20)
    g.queue_free()
    await process_frame
    var e=load("res://endless.tscn").instantiate()
    root.add_child(e)
    await process_frame
    e.start_endless()
    e.enemy_type=12
    e.enemy_hp=10
    e.additional_enemies.clear()
    e.additional_enemies.append({"type":10,"hp":8})
    e.additional_enemies.append({"type":18,"hp":9})
    e.repair_group()
    assert(e.enemy_hp==16 and e.additional_enemies[0].hp==14)
    assert(e.group_has(e.FactoryEnemies.POWER))
    e.additional_enemies.pop_back()
    assert(not e.group_has(e.FactoryEnemies.POWER))
    e.additional_enemies.clear()
    e.queue_free()
    await process_frame
    print("PASS 20 campaign enemies, group heal and boost removal")
    quit()
