#!/usr/bin/env python3
"""Python reference mirror of the simplified 3D game lab.

This checks JSON authoring and numerical solver contracts; the Godot engine
smoke test must also run. Not a claim of calibrated physical measurements.
"""
from __future__ import annotations
from pathlib import Path
import json, math
ROOT=Path(__file__).resolve().parents[1]


def profiles() -> dict:
    doc=json.loads((ROOT/'data'/'experiment_profiles.json').read_text(encoding='utf8'))
    assert doc['schema']=='wonderforge.expansion.experiment-profiles.v1'
    return {p['quest_id']:p for p in doc['profiles']}


def evaluate(profile:dict, first:str, second:str, setting:float) -> dict:
    if not isinstance(setting,(int,float)) or isinstance(setting,bool) or not math.isfinite(setting) or setting<0 or setting>100:
        return {'valid':False}
    if not first or not second or first==second:return {'valid':False}
    a,b=profile['primary_kit'],profile['alternative_kit']
    if len(a)!=2 or len(b)!=2:return {'valid':False}
    main={first,second}==set(a)
    alternative={first,second}==set(b)
    appropriate=main or alternative
    partial=bool(set((first,second)) & set(a+b))
    error=abs(setting-profile['optimal_setting'])
    ratio=(0.70 if appropriate else 1.35 if partial else 1.75)+error*0.009
    target=profile['target']
    if not isinstance(target,(int,float)) or target<=0 or not math.isfinite(target) or profile['comparison'] not in ('lte','gte'):
        return {'valid':False}
    value=target*ratio if profile['comparison']=='lte' else target/ratio
    if profile['unit']=='%':value=min(100.,value)
    value=max(0.,math.floor(value*1000+.5)/1000)
    passed=appropriate and error<=profile['acceptable_deviation'] and (value<=target if profile['comparison']=='lte' else value>=target)
    return {'valid':True,'passed':passed,'value':value,
            'kit':'alternative' if alternative else 'primary' if main else 'unmatched','target':target}


def metrics_of_all_solutions() -> dict:
    index=profiles()
    report={}
    for qid,p in index.items():
        best=[]
        for name in ['primary_kit','alternative_kit']:
            x=evaluate(p,*p[name],p['optimal_setting'])
            best.append({'kit':name,'score':x['value'],'passed':x['passed']})
        report[qid]=best
    return report

if __name__=='__main__':
    report=metrics_of_all_solutions()
    print(json.dumps({'tested':len(report),'all_pass':all(v['passed'] for values in report.values() for v in values),'result':report},indent=2))
