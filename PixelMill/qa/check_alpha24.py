from pathlib import Path
import re
s=(Path(__file__).parents[1]/'scripts/main.gd').read_text()
controls={}
for key,x,y in re.findall(r'const (PAD_LEFT|PAD_RIGHT|QUICK_HP|QUICK_EP|QUICK_REPAIR|QUICK_PARRY|SKILL_SHIELD|SKILL_DASH|SKILL_PULSE|SKILL_MINE|ACTION_JUMP|ACTION_ATTACK) := Vector2\((\d+), (\d+)\)',s):
    controls[key]=(int(x),int(y))
assert len(controls)==12, controls
assert len({controls[k][1] for k in ['QUICK_HP','QUICK_EP','QUICK_REPAIR','QUICK_PARRY']})==1
assert len({controls[k][1] for k in ['SKILL_SHIELD','SKILL_DASH','SKILL_PULSE']})==1
assert controls['ACTION_JUMP'][0]==controls['ACTION_ATTACK'][0]
assert controls['SKILL_SHIELD'][0]==controls['SKILL_MINE'][0]
for k in controls:
    assert s.count('hit_control(p, '+k+',')>=1, k
    assert s.count('button('+k+',')>=1, k
for a,b in [('QUICK_HP','QUICK_EP'),('QUICK_EP','QUICK_REPAIR'),('QUICK_REPAIR','QUICK_PARRY'),('SKILL_SHIELD','SKILL_DASH'),('SKILL_DASH','SKILL_PULSE')]:
    assert abs(controls[a][0]-controls[b][0])>=65
assert controls['ACTION_ATTACK'][1]+47<=540
assert controls['ACTION_ATTACK'][0]+47<=960
print('Alpha 2.4: UI/input layout checks PASS (12 controls)')
