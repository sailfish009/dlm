#!/usr/bin/env python3
import hashlib, json, subprocess, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def main():
    out=ROOT/'out'; out.mkdir(exist_ok=True)
    p=subprocess.run([sys.executable,str(ROOT/'tools/run_dlm_repl_nl_demo_0834.py')],capture_output=True,text=True,timeout=120,cwd=str(ROOT),errors='replace')
    txt=(p.stdout or '')+(p.stderr or '')
    (out/'dlm_repl_nl_0834_verify.txt').write_text(txt)
    png=ROOT/'assets/dlm_repl_nl_0834.png'; tr=ROOT/'assets/dlm_repl_nl_0834_transcript.txt'
    checks={}
    checks['rc0']=(p.returncode==0)
    checks['png_exists']=png.exists() and png.stat().st_size>10000
    checks['transcript_exists']=tr.exists()
    t=tr.read_text() if tr.exists() else ''
    checks['has_nl_instruction']=('human/llm> please repair agent_workspace/op0.mlir' in t)
    checks['has_dialogue']=('24 plus 17 is 41' in t and 'leftover pizza' in t)
    checks['has_task_execution']=(('read_file' in t) and ('run_public_tests' in t) and ('apply_patch' in t) and ('hidden tests pass 2/2' in t) and ('LLM judge' in t))
    ok=all(checks.values())
    manifest={'version':'dlm_v0.0834','gate':'G-DLM-REPL-DEMO-0834','checks':checks,
      'png_sha256':sha(png) if png.exists() else '',
      'transcript_sha256':sha(tr) if tr.exists() else '',
      'demo_source_sha256':sha(ROOT/'tools/run_dlm_repl_nl_demo_0834.py')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (out/'repl_demo_0834_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    print('REPLDEMO checks',sum(1 for v in checks.values() if v),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('G-DLM-REPL-DEMO-0834','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
