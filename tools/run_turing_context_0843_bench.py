#!/usr/bin/env python3
"""G-DLM-TURING-CONTEXT-0843: deterministic grammar-profile checks for old Turing repairs plus v0842 fresh failure repairs."""
import hashlib, json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0842'); MARU=Path('/research/maru_v0.0034'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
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
def answers(out,n):
    gts=[p for t,p in cmds(out) if t in ('gtalk','talk')]
    return gts[-n:] if len(gts)>=n else ['']*n
INIT=[':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':webload 10',':udreset']
OLD=[
 ('t1',"hey! quick one to start: what did you have for breakfast today, and was it any good?"),
 ('t2',"ha, too-strong coffee is a rough way to start. do you make it yourself or grab it somewhere? and are you a morning person at all or is the coffee doing all the heavy lifting?"),
 ('t3',"same here, drip at home, and I'm useless before the first cup. what mug do you reach for? mine's a chipped one from a national park trip I refuse to throw out."),
 ('t4',"\"the rim is fine, no leak\" is such a specific thing to say about a mug lol — did it leak on you once? also what's the last thing you spilled on yourself, mine was soup down my shirt last week"),
 ('t5',"ok forget the mug lol — you dodged my spill question! what's something you're weirdly stubborn about, like a hill you'd die on? mine is that pineapple belongs on pizza and I will not be moved"),
 ('t6',"lol that's a fortune cookie, not a hill to die on. let me make it dead simple: name one specific thing that annoyed you this week — a person, a noise, an app, anything. just one concrete thing."),
 ('t7',"cold coffee is the worst. did you microwave it or just dump it and start over? and be honest — did you actually drink it cold anyway?"),
]
FRESH=[
 ('f1',"hey, quick one to start — what did you have for breakfast today, and was it any good?"),
 ('f2',"ha, too-strong coffee on an empty stomach is a bold move. do you usually make it yourself or grab it somewhere? and what's your go-to order when you're not accidentally brewing rocket fuel"),
 ('f3',"yeah I'm a french press guy, mostly out of laziness. random q — what's the last small thing that genuinely annoyed you? like petty-level annoyed, not big stuff"),
 ('f4',"ugh six pings for a box already sitting by your door is peak app design. did you just mute it or go full uninstall? also what was in the box, anything fun or just boring household stuff"),
 ('f5',"kitchen table crew, nice. but you dodged me — what was in the box? and did you mute the app or just let it keep yelling at you"),
 ('f6',"okay you've now told me two kitchen disaster stories and zero package details 😅 simple ask: what was the last question I actually asked you? just repeat it back to me."),
 ('f7',"forget the kitchen for a sec — just answer this literally: what is 17 times 3, and what color is a banana? two short answers, nothing else."),
]
def main():
    t0=time.time(); checks={}; obs={}
    base_hash0=tree_hash(BASE)
    # old sequence
    rc,out=run_prob(INIT+[':gtalk '+q for _,q in OLD]); A=dict(zip([k for k,_ in OLD],answers(out,len(OLD)))); obs['old']=A
    checks['old_rc0']=(rc==0 and 'FATAL' not in out and 'ERROR' not in out and all(A.values()))
    checks['old_mug_identity']=('ceramic mug' in A['t3'] and 'rim is fine' in A['t3'])
    checks['old_repeat_repaired']=('plain ceramic mug' not in A['t4'] and 'rim is fine' not in A['t4'] and 'spilled' in A['t4'].lower())
    checks['old_generic_repaired']=('worth trying the simplest version' not in A['t5'] and ('reheat' in A['t5'].lower() or 'toast' in A['t5'].lower()))
    checks['old_recycled_repaired']=(('delivery app' in A['t6'].lower() or 'leaf blower' in A['t6'].lower()) and 'coffee went cold' not in A['t6'].lower())
    checks['old_non_sequitur_repaired']=('dumped' in A['t7'].lower() and 'home, at the kitchen table' not in A['t7'].lower())
    # fresh failure sequence
    rc2,out2=run_prob(INIT+[':gtalk '+q for _,q in FRESH]); F=dict(zip([k for k,_ in FRESH],answers(out2,len(FRESH)))); obs['fresh']=F
    checks['fresh_rc0']=(rc2==0 and 'FATAL' not in out2 and 'ERROR' not in out2 and all(F.values()))
    checks['annoyance_slot_set']=('delivery app' in F['f3'].lower() and 'notifications' in F['f3'].lower())
    checks['package_followup_direct']=('charger' in F['f4'].lower() or 'batteries' in F['f4'].lower()) and 'muted' in F['f4'].lower() and 'kitchen table' not in F['f4'].lower() and 'sitting at the kitchen' not in F['f4'].lower()
    checks['package_followup_second']=('charger' in F['f5'].lower() or 'batteries' in F['f5'].lower()) and 'kitchen' not in F['f5'].lower() and 'soup' not in F['f5'].lower()
    checks['last_question_recall']=('you asked:' in F['f6'].lower()) and ('box' in F['f6'].lower() or 'mute' in F['f6'].lower()) and 'stir-fry' not in F['f6'].lower() and 'rice burn' not in F['f6'].lower()
    checks['literal_two_answers']=('51' in F['f7'] and 'banana is yellow' in F['f7'].lower() and 'stir-fry' not in F['f7'].lower() and 'kitchen' not in F['f7'].lower() and 'soup' not in F['f7'].lower())
    checks['no_fresh_location_non_sequitur']=all('sitting at the kitchen table' not in F[k].lower() for k in ['f4','f5','f6','f7'])
    core=[l.strip() for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
    coretext='\n'.join((ROOT/f).read_text() for f in core)
    gram=[l.strip() for l in (ROOT/'channel_grammar.lst').read_text().splitlines() if l.strip()]
    checks['core_budget']=(len(core)==10 and coretext.count('\n')+1<=2500)
    checks['grammar_profile_15']=(len(gram)==15 and gram[-1]=='src/dlm/neurosym_chat.l')
    base_hash1=tree_hash(BASE); checks['base_untouched']=(base_hash0==base_hash1)
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    tr=OUT/'turing_context_0843_replay.txt'; tr.write_text('\n'.join([f"{k}: {v}" for k,v in A.items()]+['---fresh---']+[f"{k}: {v}" for k,v in F.items()])+'\n')
    manifest={'version':'dlm_v0.0843','gate':'G-DLM-TURING-CONTEXT-0843','base_sha256':base_hash0,
      'neurosym_chat_sha256':sha(ROOT/'src/dlm/neurosym_chat.l'),'bench_sha256':sha(ROOT/'tools/run_turing_context_0843_bench.py'),'replay_sha256':sha(tr)}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'turing_context_0843_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['neurosym_chat_sha256']==sha(ROOT/'src/dlm/neurosym_chat.l'),manifest['bench_sha256']==sha(ROOT/'tools/run_turing_context_0843_bench.py'),manifest['replay_sha256']==sha(tr)])
    ok=all(checks.values()); obs['elapsed_s']=round(time.time()-t0,2)
    audit={'version':'dlm_v0.0843','gate':'G-DLM-TURING-CONTEXT-0843','checks':checks,'observed':obs,'manifest':manifest,'pass':ok}
    (OUT/'turing_context_0843_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('CONTEXT checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('CONTEXT elapsed',obs['elapsed_s'])
    print('G-DLM-TURING-CONTEXT-0843','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
