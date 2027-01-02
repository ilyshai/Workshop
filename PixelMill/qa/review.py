from pathlib import Path
import sys
root=Path(__file__).resolve().parents[1]
code=(root/'scripts/main.gd').read_text(encoding='utf-8')
art=root/'art'
checks={
 '8 sector backgrounds': all((art/f'gothic_sector_{i}.jpg').exists() for i in range(1,9)),
 'Hero animation stages': all((art/f'hero_upgrade_{i}.png').exists() for i in range(1,6)),
 'Six robot spritesheets': all((art/f'creature_{i}_6.png').exists() for i in range(1,7)),
 'HP and energy': all(t in code for t in ['draw_ui_bar','MAX_ENERGY','spend_energy']),
 'Checkpoint and respawn': all(t in code for t in ['checkpoint_active','respawn_x','КОНТРОЛЬНАЯ ТОЧКА']),
 'Parry and cooldown': all(t in code for t in ['use_parry','parry_window','parry_cooldown']),
 'Enemy AI': all(t in code for t in ['enemy_state','enemy_enraged','enemy_attack_timer']),
 'Boss eight attacks': all(t in code for t in ['double_slam','orb_burst','feint','minefield','charge','bolts','sweep','slam']),
 'Mobile touch input': all(t in code for t in ['InputEventScreenTouch','update_touch']),
 'Saves and difficulty': all(t in code for t in ['save_game','load_game','difficulty']),
 'Combat effects': all(t in code for t in ['damage_numbers','debris_particles','footstep_fx']),
 'Ending': all(t in code for t in ['final_stage','КОНЕЦ ГЛАВЫ ПЕРВОЙ']),
}
for name,passed in checks.items(): print(('OK' if passed else 'FAIL')+' | '+name)
print('Static audit only. Godot runtime validation not available in this environment.')
sys.exit(0 if all(checks.values()) else 1)
