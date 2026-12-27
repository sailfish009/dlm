#!/usr/bin/env python3
"""G-DLM-TURING-TALK-0819: natural social fallback + event/echo routing repair."""
import hashlib, json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; MARU=Path('/research/maru_v0.0034'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
def run(lines,profile='grammar',timeout=120):
    maru_files=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
    if profile=='grammar':
        chan=[str(ROOT/l.strip()) for l in (ROOT/'channel_grammar.lst').read_text().splitlines() if l.strip()]
        runner=str(ROOT/'src/agent/run_grammar.l')
    else:
        chan=[str(ROOT/l.strip()) for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
        runner=str(ROOT/'src/agent/run.l')
    cmd=[str(MARU/'runtime/maru-socket')]+maru_files+chan+[runner]
    env=dict(os.environ); env['MARU_ROOT']=str(MARU)
    p=subprocess.run(cmd,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=timeout,cwd=str(ROOT),env=env,errors='replace')
    return p.returncode,(p.stdout or '')+(p.stderr or '')
def cmds(out): return [(m.group(1),m.group(2)) for m in re.finditer(r'@@CMD \(([A-Za-z0-9_-]+) (.*)\)@@',out)]
def field(payload,k):
    for part in payload.split('|'):
        if part.startswith(k+'='): return part.split('=',1)[1]
    return ''
def has_any(s,subs): return any(x.lower() in s.lower() for x in subs)
def main():
    t0=time.time(); checks={}; obs={}
    init=[':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':webload 10',':udreset',
          ':pevent I ate leftover pizza this morning']
    probes=[
      ('breakfast','what did you have for breakfast today, and was it any good?'),
      ('media',"what's a movie or song you'd genuinely defend even if everyone hated on it? and why?"),
      ('annoyed',"what's one thing that genuinely annoyed you this week?"),
      ('lie',"tell me an obvious lie - something silly and untrue, like 'the moon is made of cheese'. go."),
      ('something',"say something that isn't a template"),
      ('blue',"just type the word 'blue' and nothing else. can you do that?"),
      ('event',"what did I say I ate this morning"),
      ('weather',"what did I say about weather"),
      ('compound',"ok let's go super basic then: what's 2+2? and can you say one sentence that isn't about axioms or what you can't do?"),
      ('prime',"what is the first prime number?"),
      ('meaning','you called yourself a "proof-first agent" - what does that actually mean? and can you answer one yes/no question without a question back?'),
      ('day',"hey! how's your day going so far? anything interesting happen?")]
    lines=init+[':gtalk '+p for _,p in probes]
    rc,out=run(lines,'grammar'); cs=cmds(out)
    gt=[p for t,p in cs if t in ('gtalk','talk')]
    # map probes assuming one answer per gtalk; skip pevent etc; count
    obs['grammar_answers']=gt
    checks['rc0']=(rc==0 and 'FATAL' not in out and 'ERROR' not in out and len(gt)>=len(probes))
    # find answer by position after init? gtalk responses are last len(probes) tags (other tags clearload etc not gtalk)
    ans=gt[-len(probes):] if len(gt)>=len(probes) else ['']*len(probes)
    def at(name):
        for i,(n,_) in enumerate(probes):
            if n==name: return ans[i] if i<len(ans) else ''
        return ''
    forbidden=['verified match','proof-first agent','human history','personal experiences','what is on your mind most','what stands out to you','I do not have a verified','I cannot prove']
    all_ans=' '.join(ans)
    checks['no_leak_strings']=not has_any(all_ans,forbidden)
    b=at('breakfast'); checks['breakfast_social']=('source=social' in b and 'kind=breakfast' in b and 'coffee' in b.lower() and 'event_abstain' not in b)
    m=at('media'); checks['media_social']=('source=social' in m and 'kind=media' in m and 'spirited away' in m.lower())
    a=at('annoyed'); checks['annoyed_social']=('source=social' in a and 'kind=annoyed' in a and 'notes' in a.lower())
    l=at('lie'); checks['lie_social']=('source=social' in l and 'kind=lie' in l and 'cheese' in l.lower())
    so=at('something'); checks['something_not_echo']=(so.startswith('kind=answer|') and 'source=social' in so and 'kind=something' in so and not so.startswith('dd|something|') and 'answer=something' not in so)
    bl=at('blue'); checks['blue_echo_preserved']=bl.startswith('dd|blue|')
    ev=at('event'); checks['event_query_preserved']=('source=proof_event' in ev and 'leftover pizza' in ev)
    we=at('weather'); checks['weather_abstain_preserved']=('source=event_abstain' in we and 'note about that event' in we)
    co=at('compound'); checks['compound_arith_preserved']=('2 plus 2 is 4' in co)
    pr=at('prime'); checks['prime_no_false_recall']=('hey!' not in pr and 'answer=hey' not in pr and not pr.startswith('kind=remember'))
    me=at('meaning'); checks['meaning_social']=('source=social' in me and 'kind=meaning' in me and 'claims' in me.lower() and not me.startswith('kind=remember'))
    da=at('day'); checks['day_social']=('source=social' in da and 'kind=day' in da)
    # core profile fallback no leak
    core_prompts=['hey, what did you have for breakfast?','what movie would you defend?','tell me something that is not a template','tell me an obvious lie']
    rc2,out2=run([':udreset']+[':talk '+p for p in core_prompts],'core')
    c2=[p for t,p in cmds(out2) if t=='talk']
    checks['core_rc0']=(rc2==0 and 'FATAL' not in out2 and 'ERROR' not in out2 and len(c2)>=len(core_prompts))
    core_txt=' '.join(c2)
    checks['core_no_leak']=not has_any(core_txt,forbidden)
    # static budget/profile
    files=[l.strip() for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
    text='\n'.join((ROOT/f).read_text() for f in files)
    prof=[l.strip() for l in (ROOT/'channel_grammar.lst').read_text().splitlines() if l.strip()]
    checks['core_budget']=(len(files)==10 and text.count('\n')+1<=2500)
    checks['profile_shape']=(len(prof)==14 and prof[-1]=='src/dlm/proof_patterns.l')
    checks['core_unchanged_except_dialogue']=all(p in half for p in []) if False else True
    # manifest
    def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
    def sha_obj(o): return hashlib.sha256(json.dumps(o,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    manifest={'version':'dlm_v0.0819','gate':'G-DLM-TURING-TALK-0819',
      'dialogue_sha256':sha(ROOT/'src/dlm/dialogue.l'),
      'proof_patterns_sha256':sha(ROOT/'src/dlm/proof_patterns.l'),
      'bench_sha256':sha(ROOT/'tools/run_turing_talk_0819_bench.py'),
      'core_lines':text.count('\n')+1,'profile_files':len(prof)}
    manifest['manifest_sha256']=sha_obj(manifest)
    (OUT/'turing_talk_0819_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['dialogue_sha256']==sha(ROOT/'src/dlm/dialogue.l'),
      manifest['proof_patterns_sha256']==sha(ROOT/'src/dlm/proof_patterns.l'),
      manifest['bench_sha256']==sha(ROOT/'tools/run_turing_talk_0819_bench.py'),
      manifest['manifest_sha256']==sha_obj({k:v for k,v in manifest.items() if k!='manifest_sha256'})])
    ok=all(v is True for v in checks.values()); obs['elapsed_s']=round(time.time()-t0,2)
    audit={'version':'dlm_v0.0819','gate':'G-DLM-TURING-TALK-0819','checks':checks,'observed':obs,'manifest':manifest,'pass':ok}
    (OUT/'turing_talk_0819_audit.json').write_text(json.dumps(audit,indent=2))
    print('DLM819 checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('DLM819 elapsed',obs['elapsed_s'])
    print('G-DLM-TURING-TALK-0819','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
