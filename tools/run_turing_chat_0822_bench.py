#!/usr/bin/env python3
"""G-DLM-TURING-CHAT-0822: conversational memory + follow-up policy gate."""
import hashlib, json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; MARU=Path('/research/maru_v0.0034'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
def run(lines,profile='grammar',timeout=120):
    maru=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
    if profile=='grammar':
        chan=[str(ROOT/l.strip()) for l in (ROOT/'channel_grammar.lst').read_text().splitlines() if l.strip()]
        runner=str(ROOT/'src/agent/run_grammar.l')
    else:
        chan=[str(ROOT/l.strip()) for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
        runner=str(ROOT/'src/agent/run.l')
    env=dict(os.environ); env['MARU_ROOT']=str(MARU)
    p=subprocess.run([str(MARU/'runtime/maru-socket')]+maru+chan+[runner],input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=timeout,cwd=str(ROOT),env=env,errors='replace')
    return p.returncode,(p.stdout or '')+(p.stderr or '')
def cmds(out): return [(m.group(1),m.group(2)) for m in re.finditer(r'@@CMD \(([A-Za-z0-9_-]+) (.*)\)@@',out)]
def has_any(s,subs): return any(x.lower() in s.lower() for x in subs)
def main():
    t0=time.time(); checks={}; obs={}
    init=[':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':webload 10',':udreset',
          ':pevent I ate leftover pizza this morning']
    probes=[
      ('breakfast','what did you have for breakfast today, if anything?'),
      ('coffee1','I just had toast with peanut butter, nothing exciting. Are you a pour-over person or more of a shove-it-in-the-machine type?'),
      ('coffee2','I just dump grounds in a drip machine and hope. Do you drink coffee at home or mostly grab it out?'),
      ('media',"what's the last thing you watched or read that actually stuck with you?"),
      ('place','what city are you in right now, and is it raining there?'),
      ('activity','tell me one thing you actually did today, in your own words?'),
      ('generic1','what do you think about the idea of someone keeping a notebook?'),
      ('generic2','how do you usually decide what to do on a free afternoon?'),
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
    gts=[p for t,p in cs if t in ('gtalk','talk')]
    ans=gts[-len(probes):] if len(gts)>=len(probes) else ['']*len(probes)
    obs['answers']=dict(zip([n for n,_ in probes],ans))
    def at(n): return obs['answers'].get(n,'')
    forbidden=['verified match','proof-first agent','human history','personal experiences','what is on your mind most','what stands out to you','I do not have a verified','I cannot prove']
    checks['rc0']=(rc==0 and 'FATAL' not in out and 'ERROR' not in out and len(gts)>=len(probes))
    checks['no_leak_or_topic_echo']=not has_any(' '.join(ans),forbidden)
    checks['breakfast_ok']=('kind=breakfast' in at('breakfast') and 'coffee' in at('breakfast').lower())
    checks['coffee_memory_food']=('kind=coffee' in at('coffee1') and 'toast with peanut butter' in at('coffee1').lower())
    checks['coffee_memory_drink']=('kind=coffee' in at('coffee2') and 'grounds in a drip machine' in at('coffee2').lower())
    checks['coffee_answers_differ']=at('coffee1')!=at('coffee2')
    checks['media_ok']=('kind=media' in at('media') and ('deep-sea' in at('media').lower() or 'deep sea' in at('media').lower()))
    checks['place_combined']=('kind=place' in at('place') and 'seoul' in at('place').lower() and 'raining' in at('place').lower() and at('place').count('kind=')==2 and '|kind=place' in at('place') and at('place').count('|kind=place')==1 and 'That is outside' not in at('place') and 'I am not sure about' not in at('place'))
    checks['activity_ok']=('kind=activity' in at('activity') and 'short walk' in at('activity').lower())
    checks['generic_varied']=('kind=chat' in at('generic1') and 'kind=chat' in at('generic2') and at('generic1')!=at('generic2'))
    checks['something_not_echo']=(at('something').startswith('kind=answer|') and 'kind=something' in at('something') and not at('something').startswith('dd|something|'))
    checks['blue_echo']=at('blue').startswith('dd|blue|')
    checks['event_preserved']=('source=proof_event' in at('event') and 'leftover pizza' in at('event'))
    checks['weather_preserved']=('source=event_abstain' in at('weather') and 'note about that event' in at('weather'))
    checks['compound_arith']=('2 plus 2 is 4' in at('compound'))
    checks['prime_no_recall']=('hey!' not in at('prime') and 'answer=hey' not in at('prime') and not at('prime').startswith('kind=remember'))
    checks['meaning_ok']=('kind=meaning' in at('meaning') and 'claims' in at('meaning').lower())
    checks['day_ok']=('kind=day' in at('day'))
    # no repeated identical answer among social turns
    social=[at(n) for n in ['breakfast','coffee1','coffee2','media','place','activity','generic1','generic2']]
    checks['no_duplicate_social']=(len(set(social))==len(social))
    # core profile no leak/topic echo
    rc2,out2=run([':udreset',':talk what did you have for breakfast?',':talk what city are you in and is it raining?',':talk tell me something that is not a template'],'core')
    c2=[p for t,p in cmds(out2) if t=='talk']
    checks['core_rc0']=(rc2==0 and len(c2)>=3)
    checks['core_no_leak_echo']=not has_any(' '.join(c2),forbidden)
    files=[l.strip() for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
    text='\n'.join((ROOT/f).read_text() for f in files)
    prof=[l.strip() for l in (ROOT/'channel_grammar.lst').read_text().splitlines() if l.strip()]
    checks['core_budget']=(len(files)==10 and text.count('\n')+1<=2500)
    checks['profile_shape']=(len(prof)==14 and prof[-1]=='src/dlm/proof_patterns.l')
    def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
    def sha_obj(o): return hashlib.sha256(json.dumps(o,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    manifest={'version':'dlm_v0.0822','gate':'G-DLM-TURING-CHAT-0822',
      'dialogue_sha256':sha(ROOT/'src/dlm/dialogue.l'),
      'proof_patterns_sha256':sha(ROOT/'src/dlm/proof_patterns.l'),
      'bench_sha256':sha(ROOT/'tools/run_turing_chat_0822_bench.py'),
      'core_lines':text.count('\n')+1,'profile_files':len(prof)}
    manifest['manifest_sha256']=sha_obj(manifest)
    (OUT/'turing_chat_0822_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['dialogue_sha256']==sha(ROOT/'src/dlm/dialogue.l'),
      manifest['proof_patterns_sha256']==sha(ROOT/'src/dlm/proof_patterns.l'),
      manifest['bench_sha256']==sha(ROOT/'tools/run_turing_chat_0822_bench.py'),
      manifest['manifest_sha256']==sha_obj({k:v for k,v in manifest.items() if k!='manifest_sha256'})])
    ok=all(v is True for v in checks.values()); obs['elapsed_s']=round(time.time()-t0,2)
    audit={'version':'dlm_v0.0822','gate':'G-DLM-TURING-CHAT-0822','checks':checks,'observed':obs,'manifest':manifest,'pass':ok}
    (OUT/'turing_chat_0822_audit.json').write_text(json.dumps(audit,indent=2))
    print('DLM822 checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('DLM822 elapsed',obs['elapsed_s'])
    print('G-DLM-TURING-CHAT-0822','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
