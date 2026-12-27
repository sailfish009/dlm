#!/usr/bin/env python3
"""Download plasmova/Superintelligence-1 from Hugging Face to an external directory.
No model weights are stored in or copied into the DLM source tree.
"""
import argparse, hashlib, json, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
REPO='plasmova/Superintelligence-1'
REQUIRED=['config.json','config.py','model.py','modeling_reasoning_lm.py','tokenizer.json','tokenizer_config.json','model.safetensors']
def sha(p,limit=None):
    h=hashlib.sha256(); n=0
    with open(p,'rb') as f:
        while True:
            b=f.read(1<<20)
            if not b: break
            h.update(b); n+=len(b)
    return h.hexdigest(),n
def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--dest',default='/research/models/Superintelligence-1'); ap.add_argument('--check',action='store_true')
    args=ap.parse_args(); dest=Path(args.dest).resolve()
    if args.check:
        ok=dest.exists() and all((dest/f).exists() for f in REQUIRED)
        print('DOWNLOAD-CHECK', 'PASS' if ok else 'FAIL', str(dest))
        if not ok: sys.exit(1)
        return
    from huggingface_hub import snapshot_download
    dest.mkdir(parents=True,exist_ok=True)
    snapshot_download(REPO,local_dir=str(dest))
    missing=[f for f in REQUIRED if not (dest/f).exists()]
    if missing: raise SystemExit('missing files: '+','.join(missing))
    files={}
    for f in REQUIRED:
        p=dest/f
        if p.name=='model.safetensors':
            h,n=sha(p); files[f]={'sha256':h,'bytes':n}
        else:
            files[f]={'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'bytes':p.stat().st_size}
    # ensure weights are not inside DLM tree
    in_tree=list(ROOT.rglob('*.safetensors'))
    manifest={'version':'dlm_v0.0835','repo':REPO,'dest':str(dest),'files':files,
              'weights_in_dlm_tree':[str(p) for p in in_tree],'no_weights_in_tree':len(in_tree)==0}
    out=ROOT/'out/download_superintelligence1_manifest.json'; out.parent.mkdir(exist_ok=True); out.write_text(json.dumps(manifest,indent=2,sort_keys=True))
    print('DOWNLOADED',str(dest),'files',len(files),'weights_in_tree',len(in_tree))
    if in_tree:
        print('WARNING: safetensors found inside DLM tree:',in_tree); sys.exit(2)
if __name__=='__main__': main()
