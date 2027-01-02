"""Static source and artwork checks for Alpha 1.4; not a Godot runtime test."""
from pathlib import Path
from PIL import Image
import re,sys
root=Path(__file__).resolve().parents[1]
code=(root/'scripts/main.gd').read_text(encoding='utf-8')
art=root/'art'
preloads=re.findall(r'preload\("res://([^"]+)"\)',code)
required=[f'gothic_sector_{i}.jpg' for i in range(1,9)]
checks={
 'Главная сцена и project.godot':(root/'main.tscn').is_file() and (root/'project.godot').is_file(),
 'Все preload-ресурсы существуют':len(preloads)>10 and all((root/r).is_file() for r in preloads),
 'Восемь фонов 960x540':all((art/r).exists() and Image.open(art/r).size==(960,540) for r in required),
 'Спрайт-листы героя и роботов':all((art/f'creature_{i}_6.png').is_file() for i in range(1,7)) and all((art/f'hero_upgrade_{i}.png').is_file() for i in range(1,6)),
 '8 уровней в сохранении':'0, NAMES.size() - 1' in code,
 'Сбор деталей сохраняется':all(k in code for k in ['"looted_ids"','"repair_kits"','"scrap"']),
 'Кнопки новых способностей':all(x in code for x in ['func use_mine()', 'func use_repair()', 'func use_dash()', '"МИНА"', '"РЕМОНТ"']),
 'Страж: пять атак':all(x in code for x in ['"sweep"','"slam"','"bolts"','"charge"','"minefield"']),
 'Турели/ловушки/платформы':all(x in code for x in ['func update_level_systems(', 'hazards.append', 'turrets.append', 'platforms.append']),
 'Клавиатура и сенсорное управление':all(x in code for x in ['InputEventScreenTouch','KEY_F','KEY_R','update_touch()']),
 'Сохранение перед выходом': 'СОХРАНИТЬ И В МЕНЮ' in code and 'mode = "menu"' in code,
}
funcs=re.findall(r'^func (\w+)\(',code,re.M)
checks['Нет повторяющихся функций']=len(funcs)==len(set(funcs))
# Light structural check strips string literals and comments before counting braces.
clean=[]
for l in code.splitlines():
 x=re.sub(r'"(?:[^"\\]|\\.)*"', '""',l)
 x=x.split('#',1)[0]
 clean.append(x)
text='\n'.join(clean)
checks['Скобки сбалансированы']=all(text.count(a)==text.count(b) for a,b in [('(',')'),('[',']'),('{','}')])
for name,good in checks.items(): print(('PASS' if good else 'FAIL')+' | '+name)
print(f'Static checks: {sum(checks.values())}/{len(checks)}. Not executed in Godot.')
sys.exit(0 if all(checks.values()) else 1)
