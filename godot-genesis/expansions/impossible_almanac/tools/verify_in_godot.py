#!/usr/bin/env python3
"""Real Godot 4.7.2 import + 36-mission engine test runner.

Requires an installed Godot binary. Never calls a language model and never
claims a pass based solely on source inspection. Reports NOT_RUN if missing.
"""
from __future__ import annotations
import argparse,json,os,re,shutil,subprocess,sys
from datetime import datetime,timezone
from pathlib import Path
REQUIRED_PREFIX='4.7.2'
ERROR_PATTERN=re.compile(r'SCRIPT ERROR|Parse Error|RUNTIME ERROR|ERROR: Invalid|ERROR: Failed|ALMANAC ENGINE TEST FAIL')


def run(command:list[str],timeout:int=180) -> dict:
    try:
        done=subprocess.run(command,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=timeout)
        log=done.stdout[-250_000:]
        return {'status':'PASS' if done.returncode==0 and not ERROR_PATTERN.search(log) else 'FAIL',
                'return_code':done.returncode,'output_tail':log[-12000:]}
    except (OSError,subprocess.TimeoutExpired) as exc:
        return {'status':'FAIL','reason':str(exc)}


def verify(project:Path,exe:str) -> dict:
    report={'engine_required':REQUIRED_PREFIX,'project':str(project.resolve()),'checks':{},
            'created_utc':datetime.now(timezone.utc).isoformat(),'status':'NOT_RUN'}
    project=project.resolve()
    if not (project/'project.godot').exists():
        report['reason']='missing project.godot';return report
    if not (project/'expansions/impossible_almanac/scenes/AlmanacMain.tscn').exists():
        report['reason']='expansion not installed';return report
    actual=shutil.which(exe) if os.path.sep not in exe else exe
    if not actual or not Path(actual).is_file():
        report['reason']='Godot engine not installed or path not found';return report
    version=run([str(actual),'--version'],timeout=20)
    report['checks']['engine_version']=version
    if version['status']!='PASS' or REQUIRED_PREFIX not in version.get('output_tail',''):
        report['status']='FAIL';report['reason']='Use pinned Godot 4.7.2 to certify engine scripts';return report
    jobs=[
        ('native_editor_import',['--headless','--path',str(project),'--editor','--quit'],180,None),
        ('full_36_quest_engine_contract',['--headless','--path',str(project),'--script','res://expansions/impossible_almanac/godot/almanac_godot_smoke.gd'],240,'ALMANAC ENGINE CONTRACT PASS'),
        ('almanac_3d_scene_60_frames',['--headless','--path',str(project),'res://expansions/impossible_almanac/scenes/AlmanacMain.tscn','--quit-after','60'],90,None),
    ]
    for label,args,timeout,required in jobs:
        checked=run([str(actual),*args],timeout=timeout)
        if required and required not in checked.get('output_tail',''):
            checked['status']='FAIL';checked['reason']='Engine did not emit required success marker'
        report['checks'][label]=checked
        if checked['status']!='PASS':
            report['status']='FAIL';return report
    report['status']='PASS'
    return report


def main():
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--project',type=Path,required=True,help='Godot project folder: godot-genesis or standalone demo')
    cli.add_argument('--godot',default='godot',help='Exact Godot 4.7.2 binary path or executable on PATH')
    cli.add_argument('--report',type=Path,default=None)
    args=cli.parse_args()
    result=verify(args.project,args.godot)
    if args.report:
        args.report.parent.mkdir(parents=True,exist_ok=True)
        args.report.write_text(json.dumps(result,indent=2)+'\n',encoding='utf8')
    print(json.dumps({'status':result['status'],'reason':result.get('reason',''),
                      'checks':{k:v['status'] for k,v in result['checks'].items()}},indent=2))
    return 0 if result['status']=='PASS' else 2
if __name__=='__main__':raise SystemExit(main())
