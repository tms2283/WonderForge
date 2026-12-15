#!/usr/bin/env python3
"""Print a playable *data contract* preview. Does not render/run Godot game."""
from __future__ import annotations
import argparse
import json
from pathlib import Path
from campaign_runtime import Campaign,choose_ambient

ROOT=Path(__file__).resolve().parents[1]


def example_event(q,stage,i,alternative=False):
    contract=stage['alternative_event'] if alternative and stage['stage_id']=='test' else stage['event']
    payload={}
    if stage['stage_id']=='predict':payload={'text':'I predict this change will improve the measured result.'}
    elif stage['stage_id']=='test' and not alternative:
        c=stage['event']
        target=c['target']
        payload={'metric':c['metric'],'unit':c['unit'],
                 'value':max(0.0,target*0.8) if c['comparison']=='lte' else target+max(1.0,target*0.1)}
    return {'event_id':f'preview-{q["id"]}-{i}', 'quest_id':q['id'],
            'type':contract['type'],'source':contract['source'],
            'tag':contract['tag'],'payload':payload}


def main():
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--seed',type=int,default=2027)
    cli.add_argument('--all',action='store_true',help='Preview all 36 quests instead of three')
    args=cli.parse_args()
    campaign=Campaign()
    quests=list(campaign.quests.values()) if args.all else list(campaign.quests.values())[:3]
    print('WONDERFORGE: THE IMPOSSIBLE ALMANAC — CONTRACT PREVIEW (NOT GODOT GAMEPLAY)')
    for q in quests:
        if not campaign.available(q['id']):continue
        print('\n'+q['title']+' — '+q['region'])
        print('  '+q['hook'])
        for i,stage in enumerate(q['stages']):
            event=example_event(q,stage,i)
            result=campaign.submit(event)
            print(f"  {stage['stage_id']:>7}: {result['status']} | {stage['objective']}")
        print('  World: '+q['persistent_world_change'])
        print('  Joke: '+q['comedic_detail'])
    encounters=json.loads((ROOT/'data'/'ambient_encounters.json').read_text(encoding='utf8'))['encounters']
    example=choose_ambient(args.seed,'Founders Valley',1,encounters)
    print('\nSeeded ambient event:',example['name'], '|',example['playful_response'])
    print('Completed:',len(campaign.completed),'| Preview reputation:',campaign.reputation)
    print('NOTE: All events in this preview are synthetic test data. No game physics was run.')

if __name__=='__main__':main()
