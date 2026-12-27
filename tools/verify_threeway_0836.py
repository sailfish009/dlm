#!/usr/bin/env python3
import hashlib, json, subprocess, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def main():
    checks={}; checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    p=subprocess.run([sys.executable,str(ROOT/'tools/download_superintelligence1.py'),'--check'],capture_output=True,text=True,timeout=60,cwd=str(ROOT))
    checks['download_check']=(p.returncode==0 and 'DOWNLOAD-CHECK PASS' in p.stdout)
    lines=['hello','what is 17 + 24?','what did you have for breakfast today?']
    inp='\n'.join(lines)+'\nquit\n'
    r=subprocess.run([sys.executable,str(ROOT/'tools/run_threeway_repl.py'),'--max-new','32','--turns','3'],input=inp,capture_output=True,text=True,timeout=180,cwd=str(ROOT),errors='replace')
    out=(r.stdout or '')+(r.stderr or ''); (OUT/'threeway_0836_verify.txt').write_text(out)
    tr=ROOT/'out/threeway_dialogue.txt'; js=ROOT/'out/threeway_dialogue.json'
    checks['rc0']=(r.returncode==0 and 'FATAL' not in out and 'ERROR' not in out)
    checks['transcript_exists']=tr.exists() and tr.stat().st_size>50
    t=tr.read_text() if tr.exists() else ''
    checks['has_human_dlm_llm']=('human/LLM-user:' in t and 'DLM:' in t and 'Superintelligence-1:' in t)
    checks['has_math_answer']=('41' in t)
    data=json.loads(js.read_text()) if js.exists() else {}
    sp=[h for h in data.get('history',[]) if h.get('speaker')=='Superintelligence-1']
    checks['json_valid']=(len(sp)>=3 and data.get('gpu_used')==False)
    checks['speaker_coverage']=all(any(h.get('speaker')==s for h in data.get('history',[])) for s in ('human','DLM','Superintelligence-1'))
    manifest={'version':'dlm_v0.0836','gate':'G-DLM-THREEWAY-0836','checks':checks,
      'transcript_sha256':sha(tr) if tr.exists() else '',
      'json_sha256':sha(js) if js.exists() else '',
      'source_sha256':sha(ROOT/'tools/run_threeway_repl.py')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'threeway_0836_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    ok=all(checks.values())
    print('THREEWAY checks',sum(1 for v in checks.values() if v),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('G-DLM-THREEWAY-0836','PASS' if ok else 'FAIL')
    if not ok: print(out[-1200:]); sys.exit(1)
if __name__=='__main__': main()
