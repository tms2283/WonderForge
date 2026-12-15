#!/usr/bin/env python3
"""Author deterministic, transparent challenge profiles for ALL 36 quests.

The model is an openly labelled gameplay approximation, NOT a real-material
physics solver. Stable IDs preserve the original expansion quest contracts.
"""
import json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
DATA=ROOT/'data'
QUESTS=json.loads((DATA/'quests.json').read_text())['quests']
PARTS=json.loads((DATA/'parts.json').read_text())['parts']
pairs=[
 ((1,13),(5,1)),((7,8),(6,7)),((14,13),(14,20)),((22,21),(2,22)),
 ((23,10),(23,11)),((15,16),(9,16)),((5,6),(5,12)),((7,8),(7,11)),
 ((2,1),(22,2)),((13,5),(13,12)),((8,20),(7,8)),((20,6),(9,20)),
 ((11,10),(2,11)),((9,16),(15,9)),((10,23),(11,23)),((21,11),(21,12)),
 ((21,22),(21,2)),((23,1),(10,23)),((4,3),(4,1)),((19,6),(19,20)),
 ((16,9),(11,16)),((22,2),(3,22)),((10,16),(11,10)),((4,3),(4,2)),
 ((9,16),(9,11)),((18,8),(18,2)),((15,16),(9,15)),((11,18),(1,18)),
 ((10,11),(9,10)),((16,15),(18,15)),((19,20),(19,6)),((8,21),(7,21)),
 ((14,19),(19,13)),((11,8),(11,2)),((17,7),(17,8)),((24,13),(24,20))
]
assert len(pairs)==len(QUESTS)==36
params=[
 'brace angle','blade pitch','cargo suspension','mirror yaw','sort threshold','drain valve',
 'counterweight arm','sampling interval','survey baseline','damping setting','wind sample period','tether damping',
 'synchronization pulse','heat exchanger interval','sensor debounce','alarm spacing','light scatter angle','sorting gate',
 'echo pulse interval','gear selection','float sampling','reflector angle','drip debounce','echo resonator position',
 'shutter hysteresis','marker separation','flow divider position','sampling bias','trigger cooldown','arrival window',
 'low gear traction','warning interval','load position','forecast sampling','shade sail angle','speed governor'
]
rows=[]
for i,(q,(a,b)) in enumerate(zip(QUESTS,pairs)):
 contract=q['stages'][2]['event']; num=i+1
 targets=[int(round(t*100)) for t in []]
 # Every quest is solvable by either of the two kits, with a forgiving tuning range.
 sweet=20+((num*17)%61)
 rows.append(dict(
   quest_id=q['id'],metric=contract['metric'],unit=contract['unit'],
   comparison=contract['comparison'],target=contract['target'],
   control_label=params[i],optimal_setting=sweet,acceptable_deviation=24,
   primary_kit=[f'almanac.part.{n:02d}' for n in a],
   alternative_kit=[f'almanac.part.{n:02d}' for n in b],
   measurement_note='Simplified, target-normalized deterministic game model; NOT structural or scientific certification.',
   experiment_instruction=f"Select either kit, tune {params[i]} near the marked calibration range, then run a controlled test. Change one variable and compare.",
   success_rule='Both selected kit parts must match one of the approved engineering solution families, and the parameter must be close enough to the documented calibration window.',
 ))
output={'schema':'wonderforge.expansion.experiment-profiles.v1','status':'PLAYABLE_SIMPLIFIED_GAME_MODEL','model_version':1,
        'model_disclaimer':'NOT a physics-engine test; actual joints, aerodynamics, forces, acoustics, and real engineering remain independent production goals.',
        'profiles':rows}
(DATA/'experiment_profiles.json').write_text(json.dumps(output,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
print('generated profiles',len(rows))
