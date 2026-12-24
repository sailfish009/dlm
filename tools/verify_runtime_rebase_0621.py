#!/usr/bin/env python3
import json, subprocess, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
import maru_runtime as MR
def main():
    rt=MR.require_runtime()
    path_ok=('maru_v0.0027' in str(rt))
    p=subprocess.run([sys.executable,str(ROOT/'tools/run_maru_lang_learn_bench.py')],cwd=str(ROOT),capture_output=True,text=True,timeout=300)
    out=(p.stdout or '')+(p.stderr or '')
    (ROOT/'out/runtime_rebase_0621_bench.txt').write_text(out)
    bench_ok=(p.returncode==0 and 'G-MARU-LANG-LEARN PASS' in out)
    checks={'runtime_is_v0027':path_ok,'v0620_bench_under_default_runtime':bench_ok}
    ok=all(checks.values())
    res={'runtime':str(rt),'checks':checks,'pass':ok}
    (ROOT/'out/runtime_rebase_0621_audit.json').write_text(json.dumps(res,indent=2))
    print('RUNTIME-REBASE runtime',rt,'bench',bench_ok,'path',path_ok)
    if not ok: print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-MARU-RUNTIME-REBASE','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
