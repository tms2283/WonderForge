#!/usr/bin/env python3
"""Safely stage the entire expansion inside a local WonderForge checkout.

Dry-run by default; --apply copies only a new isolated folder.
Never rewrites an existing destination, core scripts, saves or Git metadata.
"""
from __future__ import annotations
import argparse
from pathlib import Path
import shutil
import sys

ROOT=Path(__file__).resolve().parents[1]


def plan(repo: Path) -> dict:
    repo=repo.expanduser().resolve()
    game=repo/'godot-genesis'
    if not (game/'project.godot').is_file() or not (game/'scripts'/'game.gd').is_file():
        raise ValueError('Target is not the existing WonderForge Godot project')
    target=game/'expansions'/'impossible_almanac'
    if target.exists() or target.is_symlink():
        raise FileExistsError('Destination already exists. No overwrite is supported: '+str(target))
    if target.is_relative_to(ROOT) or ROOT.is_relative_to(target):
        raise ValueError('Refusing self-copy')
    return {'source':ROOT,'target':target}


def main():
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--repo',required=True,type=Path,help='Path of the existing WonderForge checkout')
    cli.add_argument('--apply',action='store_true',help='Actually copy; default preview only')
    args=cli.parse_args()
    try:
        p=plan(args.repo)
        print('SOURCE:',p['source'])
        print('TARGET:',p['target'])
        print('MODE:','COPY NEW EXPANSION ONLY' if args.apply else 'DRY RUN — no writes')
        if args.apply:
            p['target'].parent.mkdir(parents=True,exist_ok=True)
            shutil.copytree(p['source'],p['target'],symlinks=False,
                ignore=shutil.ignore_patterns('__pycache__','*.pyc','.pytest_cache'))
            print('COPIED:',p['target'])
        else:
            print('To opt in: add --apply after confirming your agent is ready.')
    except (ValueError,FileExistsError,OSError) as e:
        print('REFUSED:',e,file=sys.stderr)
        return 2
    return 0

if __name__=='__main__':raise SystemExit(main())
