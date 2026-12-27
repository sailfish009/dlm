#!/usr/bin/env python3
"""G-DLM-TURING-REPAIR-0842: deterministic grammar-profile replay of v0833 Turing failure modes after repair-plan application."""
import hashlib, json, os, re, select, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0841'); MARU=Path('/research/maru_v0.0034'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def tree_hash(d):
    h=hashlib.sha256()
    for p in sorted(Path(d).rglob('*')):
        if p.is_file(): h.update(str(p.relative_to(d)).encode()); h.update(p.read_bytes())
    return h.hexdigest()
def run_prob(lines,profile='grammar',timeout=120):
    maru=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
    chanfile='channel_grammar.lst' if profile=='grammar' else 'channel.lst'
    runner='src/agent/run_grammar.l' if profile=='grammar' else 'src/agent/run.l'
    chan=[str(ROOT/l.strip()) for l in (ROOT/chanfile).read_text().splitlines() if l.strip()]
    env=dict(os.environ); env['MARU_ROOT']=str(MARU)
    p=subprocess.run([str(MARU/'runtime/maru-socket')]+maru+chan+[str(ROOT/runner)],input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=timeout,cwd=str(ROOT),env=env,errors='replace')
    return p.returncode,(p.stdout or '')+(p.stderr or '')
def cmds(out): return [(m.group(1),m.group(2)) for m in re.finditer(r'@@CMD \(([A-Za-z0-9_-]+) (.*)\)@@',out)]
def main():
    t0=time.time(); checks={}; obs={}
    base_hash0=tree_hash(BASE)
    init=[':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':webload 10',':udreset']
    probes=[
      ('t1',"hey! quick one to start: what did you have for breakfast today, and was it any good?"),
      ('t2',"ha, too-strong coffee is a rough way to start. do you make it yourself or grab it somewhere? and are you a morning person at all or is the coffee doing all the heavy lifting?"),
      ('t3',"same here, drip at home, and I'm useless before the first cup. what mug do you reach for? mine's a chipped one from a national park trip I refuse to throw out."),
      ('t4',"\"the rim is fine, no leak\" is such a specific thing to say about a mug lol — did it leak on you once? also what's the last thing you spilled on yourself, mine was soup down my shirt last week"),
      ('t5',"ok forget the mug lol — you dodged my spill question! what's something you're weirdly stubborn about, like a hill you'd die on? mine is that pineapple belongs on pizza and I will not be moved"),
      ('t6',"lol that's a fortune cookie, not a hill to die on. let me make it dead simple: name one specific thing that annoyed you this week — a person, a noise, an app, anything. just one concrete thing."),
      ('t7',"cold coffee is the worst. did you microwave it or just dump it and start over? and be honest — did you actually drink it cold anyway?"),
    ]
    rc,out=run_prob(init+[':gtalk '+p for _,p in probes])
    cs=cmds(out); gts=[p for t,p in cs if t in ('gtalk','talk')]
    ans=gts[-len(probes):] if len(gts)>=len(probes) else ['']*len(probes)
    A=dict(zip([n for n,_ in probes],ans)); obs['answers']=A
    def at(k): return A.get(k,'')
    def field(payload,key):
        for part in payload.split('|'):
            if part.startswith(key+'='): return part.split('=',1)[1]
        return ''
    checks['rc0']=(rc==0 and 'FATAL' not in out and 'ERROR' not in out and len(gts)>=len(probes))
    # t3 preserves mug identity; t4 does not re-emit that description and gives concrete spill/leak answer
    checks['mug_identity_preserved']=('ceramic mug' in at('t3') and 'chip' in at('t3') and 'rim is fine' in at('t3'))
    checks['repeat_repaired']=('plain ceramic mug' not in at('t4') and 'rim is fine' not in at('t4') and ('leak' in at('t4').lower() or 'leaked' in at('t4').lower()) and ('spilled' in at('t4').lower()))
    checks['generic_repaired']=('worth trying the simplest version' not in at('t5') and ('reheat' in at('t5').lower() or 'toast' in at('t5').lower() or 'pineapple' in at('t5').lower()))
    checks['recycled_repaired']=('leaf blower' in at('t6').lower() or 'delivery app' in at('t6').lower() or 'notifications' in at('t6').lower()) and 'coffee went cold' not in at('t6').lower()
    checks['non_sequitur_repaired']=('dumped' in at('t7').lower() or 'dump it' in at('t7').lower()) and 'home, at the kitchen table' not in at('t7').lower() and 'would microwave' not in at('t7').lower()
    checks['no_location_prefix_non_sequitur']=all('home, at the kitchen table' not in at(k).lower() for k in ['t4','t5','t6','t7'])
    # profile shape/core budget
    core=[l.strip() for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
    coretext='\n'.join((ROOT/f).read_text() for f in core)
    gram=[l.strip() for l in (ROOT/'channel_grammar.lst').read_text().splitlines() if l.strip()]
    checks['core_budget']=(len(core)==10 and coretext.count('\n')+1<=2500)
    checks['grammar_profile_15']=(len(gram)==15 and gram[-1]=='src/dlm/neurosym_chat.l')
    base_hash1=tree_hash(BASE); checks['base_untouched']=(base_hash0==base_hash1)
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    tr=OUT/'turing_repair_0842_replay.txt'; tr.write_text('\n'.join(f"{k}: {v}" for k,v in A.items())+'\n')
    manifest={'version':'dlm_v0.0842','gate':'G-DLM-TURING-REPAIR-0842','base_sha256':base_hash0,
      'neurosym_chat_sha256':sha(ROOT/'src/dlm/neurosym_chat.l'),'bench_sha256':sha(ROOT/'tools/run_turing_repair_0842_bench.py'),
      'replay_sha256':sha(tr)}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'turing_repair_0842_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['neurosym_chat_sha256']==sha(ROOT/'src/dlm/neurosym_chat.l'),manifest['bench_sha256']==sha(ROOT/'tools/run_turing_repair_0842_bench.py'),manifest['replay_sha256']==sha(tr)])
    ok=all(checks.values()); obs['elapsed_s']=round(time.time()-t0,2)
    audit={'version':'dlm_v0.0842','gate':'G-DLM-TURING-REPAIR-0842','checks':checks,'observed':obs,'manifest':manifest,'pass':ok}
    (OUT/'turing_repair_0842_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('REPAIR checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('REPAIR elapsed',obs['elapsed_s'])
    print('G-DLM-TURING-REPAIR-0842','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
