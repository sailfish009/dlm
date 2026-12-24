#!/usr/bin/env python3
"""Data conversion only: MeowLLM train.jsonl -> balanced 3000-row TSV.
Learning itself runs inside the DLM/Maru REPL (:meowingest/:meowfit)."""
import json, random, sys
from pathlib import Path
from collections import defaultdict
ROOT=Path(__file__).resolve().parents[1]
SRC=Path('/research/MeowLLM/data/train.jsonl')
EVAL=Path('/research/MeowLLM/meow/eval_cases.py')
OUT=ROOT/'data'
def main():
    by=defaultdict(list)
    for line in SRC.read_text().splitlines():
        if not line.strip():continue
        r=json.loads(line)
        by[r['category']].append(r)
    cats=sorted(by)
    train=[]
    for c in cats: train.extend(by[c][:200])
    # build shuffled-label control (deterministic)
    rng=random.Random(20261224)
    shuffled=list(train)
    # shuffle category field only, keeping input/output pairs intact
    cats_col=[r['category'] for r in shuffled]
    rng.shuffle(cats_col)
    sh=[
        {'input':r['input'],'output':r['output'],'category':cats_col[i]}
        for i,r in enumerate(shuffled)
    ]
    def write_tsv(path, rows):
        with open(path,'w') as f:
            for r in rows:
                # TSV fields; replace tabs/newlines defensively
                inp=r['input'].replace('\t',' ').replace('\n',' ').strip()
                out=r['output'].replace('\t',' ').replace('\n',' ').strip()
                cat=r['category'].strip()
                f.write(f'{inp}\t{out}\t{cat}\n')
    OUT.mkdir(exist_ok=True)
    write_tsv(OUT/'meow_train_3000.tsv', train)
    write_tsv(OUT/'meow_train_3000_shuffled.tsv', sh)
    print('MEOW-DATA train',len(train),'cats',len(cats),'shuffled',len(sh),'path',OUT/'meow_train_3000.tsv')
if __name__=='__main__': main()
