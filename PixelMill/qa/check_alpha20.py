"""Godot-independent structural tests for DeadWorkshop Alpha 2.0.
Does not replace running Godot on an Android device.
"""
from pathlib import Path
from PIL import Image, ImageChops
import re, wave, sys

BASE = Path(__file__).resolve().parents[1]
SRC = (BASE/'scripts'/'main.gd').read_text(encoding='utf-8')
issues=[]
checks=0

def test(condition, name):
    global checks
    checks += 1
    if not condition:issues.append(name)

# All twenty enemy files exist, contain an eight-frame strip, and have alpha.
checksums=set()
for i in range(20):
    f=BASE/'art'/f'enemy_type_{i:02d}.png'
    test(f.is_file(), f'enemy_type_{i:02} exists')
    if not f.exists():continue
    im=Image.open(f).convert('RGBA')
    test(im.size == (1024,144),f'enemy_type_{i:02} has 8x128x144')
    test(im.getbbox() is not None,f'enemy_type_{i:02} nonempty')
    h=im.crop((0,0,128,144)).tobytes()
    checksums.add(hash(h))
    fr0=im.crop((0,0,128,144));fr4=im.crop((4*128,0,5*128,144))
    test(ImageChops.difference(fr0,fr4).getbbox() is not None,f'enemy_type_{i:02} attack differs')
test(len(checksums)==20,'20 visually distinct first frames')

for i in range(6):
    f=BASE/'art'/('hero_walk_8.png' if i==0 else f'hero_upgrade_{i}.png')
    test(f.exists(),f'hero stage {i} exists')
    if f.exists():test(Image.open(f).size==(1024,192),f'hero stage {i} is eight frames')

test('func perform_octagon_attack()' in SRC,'octagon attack function')
test('perform_crowbar_attack' not in SRC,'old crowbar function removed')
test('var burst := combo_step == 2' in SRC,'octagon 3-hit combo')
test('var in_front :=' in SRC,'directional hitbox')
test('burst and absf(delta_x)' in SRC,'radial burst hitbox')
test('energy -= 12.0' in SRC,'energy cost for charged finisher')
test('func octagon_points(' in SRC and 'range(8)' in SRC,'8-sided polygon generator')
test('draw_octagon(head, 16.0' in SRC,'octagon weapon visual')
test('"ОКТАГОН"' in SRC,'mobile octagon button')
test('boss_form == 0:' in SRC and 'boss_form == 3:' in SRC,'five boss silhouettes')
test('float(4 + int(room / 20)' in SRC,'enemy HP bar ratio corrected')
test('room_map_cell(' in SRC and 'WORLD_ROOMS := 100' in SRC,'100-room world kept')
test('inventory_visible' in SRC and 'med_potions' in SRC and 'energy_drinks' in SRC,'inventory and consumables kept')
test('res://audio/octagon_hit.wav' in SRC and (BASE/'audio'/'octagon_hit.wav').is_file(),'unique attack sound')
with wave.open(str(BASE/'audio'/'octagon_hit.wav')) as wav:
    test(wav.getnframes()>4000 and wav.getframerate()>=16000,'valid wav sound')

# Resource paths literal loads: no accidentally missing files.
for res in re.findall(r'(?:preload|load)\("(res://[^"%]+)"\)', SRC):
    test((BASE/res[6:]).is_file(),f'resource present {res}')
# Basic balanced delimiters, ignoring comments & literals.
def basic_balanced(text):
    st=[]
    for ln in text.splitlines():
        ln=re.sub(r'\"(?:[^\"\\]|\\.)*\"', '""',ln)
        ln=ln.split('#',1)[0]
        for ch in ln:
            if ch in '([{':st.append(ch)
            elif ch in ')]}':
                if not st or '([{'.index(st.pop())!=')]}'.index(ch):return False
    return not st

test(basic_balanced(SRC),'basic script delimiter balance')
print(f'{checks-len(issues)}/{checks} structural checks passed')
if issues:
    print('FAILED:','; '.join(issues));sys.exit(1)
