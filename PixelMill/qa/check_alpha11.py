from pathlib import Path
p=Path(__file__).resolve().parents[1]
s=(p/'scripts/main.gd').read_text()
checks={
 'scene':(p/'main.tscn').exists(),
 'project':(p/'project.godot').exists(),
 'sprites':all((p/f'art/robot_{i}_6.png').exists() for i in range(1,6)),
 'hero_walk':(p/'art/hero_walk_8.png').exists(),
 'combo': 'func perform_crowbar_attack()' in s,
 'fixed_projectile_direction': 'projectile_directions[i]' in s,
 'multi_touch_hold': '\tjump_held = false\n\tfor v in touches.values():' in s,
 'no_invalid_elif': 'else: pass\n\telif' not in s,
}
for name,ok in checks.items():print(('PASS' if ok else 'FAIL'),name)
if not all(checks.values()):raise SystemExit(1)
