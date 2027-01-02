from pathlib import Path
from PIL import Image, ImageChops
import re
root=Path(__file__).resolve().parents[1]
script=(root/'scripts/main.gd').read_text('utf-8')
expected={'idle':4,'walk':8,'run':8,'jump':4,'attack':4,'dash':4}
checks=0
for name,n in expected.items():
 p=root/'art'/f'bug_{name}.png'
 assert p.is_file(),f'Missing {p}'
 im=Image.open(p).convert('RGBA')
 assert im.size==(192*n,224), (name,im.size)
 assert im.getchannel('A').getextrema()==(0,255),f'{name}: alpha error'
 for idx in range(n):
  tile=im.crop((idx*192,0,(idx+1)*192,224))
  alpha=tile.getchannel('A')
  assert alpha.getbbox() is not None,(name,idx)
  checks+=1
 assert f'res://art/bug_{name}.png' in script
 if n>1:
  assert any(ImageChops.difference(im.crop((0,0,192,224)),im.crop((i*192,0,(i+1)*192,224))).getbbox() is not None for i in range(1,n))
checks+=1
for snippet in ['anim_id = 4','anim_id = 5','anim_id = 3','anim_id = 2','anim_id = 1','anim_id = 0', 'draw_bug_cyber_parts(upgrades, bob)', 'draw_texture_rect_region(','float(anim_frame) * BUG_FRAME_W']:
 assert snippet in script, snippet
 checks+=1
assert 'var hero_upgrades' not in script and 'var hero_walk:' not in script
checks+=1
assert '\t' not in script, 'tab indentation remains'
checks+=1
assert 'const WORLD_ROOMS := 50' in script
checks+=1
for path in re.findall(r'preload\("res://([^"%]+)"\)',script):
 assert (root/path).is_file(),f'Missing preload resource {path}'
 checks+=1
print(f'PASS: {checks} verified animation, script and resource conditions')
