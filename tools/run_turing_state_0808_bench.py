#!/usr/bin/env python3
"""G-DLM-TURING-STATE-0808: input-state manifest + coverage audit over v0.0807 behavior."""
import csv, hashlib, json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; MARU=Path('/research/maru_v0.0034'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
sys.path.insert(0, str(ROOT/'tools'))
import turing_state_manifest as tsm
def run(lines,timeout=90):
    files=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
    files += [str(ROOT/l.strip()) for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
    files += [str(ROOT/'src/agent/run.l')]
    env=dict(os.environ); env['MARU_ROOT']=str(MARU)
    t=time.time(); p=subprocess.run([str(MARU/'runtime/maru-socket')]+files,input='\n'.join(lines)+'\n',
      capture_output=True,text=True,timeout=timeout,cwd=str(ROOT),env=env,errors='replace')
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-t,2)
def parse_cmds(out): return [(m.group(1),m.group(2)) for m in re.finditer(r'@@CMD \(([A-Za-z0-9_-]+) (.*)\)@@',out)]
def answer_of(p):
    if p.startswith('arithmetic|') or p.startswith('dd|'): return p.split('|')[1] if '|' in p else p
    if p.startswith('web|'):
        q=p.split('|')
        if len(q)>5 and q[1]=='single': return q[5]
        if len(q)>3 and q[1]=='conflict': return q[3]
    return p
def main():
    checks={}; obs={}
    # Session A: v0.0806 behavior must stay green.
    linesA=[':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':webload 8',':udreset',':agentreset',
      ':talk 2 + 2 = ?',":talk what's 17 times 3?",':talk 17*3',':talk my name is Alex',':talk 2+2? and what is my name?',
      ':talk I had coffee and emails this morning',':talk what did I say about coffee?',':talk hello thanks',':agentdecision',
      ':talk are you a morning person?',':agentdecision',':aquery (Entity user-name Alex)',':aquery (Turn ?n ?k)',
      ':avalues name (AgentState current)',':avalues impasse (AgentState current)',':talk how much is it please',
      ':talk good morning anna',':agentstate']
    rcA,outA,elA=run(linesA); cA=parse_cmds(outA); byA={}
    for t,p in cA: byA.setdefault(t,[]).append(p)
    talksA=[answer_of(p) for t,p in cA if t=='talk']
    checks['rc0_A']=rcA==0 and 'FATAL' not in outA and 'ERROR' not in outA
    checks['arith_symbols']=('2 plus 2 is 4' in talksA[0] and '17 times 3 is 51' in talksA[1] and '17 times 3 is 51' in talksA[2])
    checks['multi_intent_old']=('2 plus 2 is 4' in talksA[4] and 'Alex' in talksA[4])
    checks['episodic_recall']=('coffee' in talksA[6].lower() and 'emails' in talksA[6].lower())
    checks['soar_impasse_tie']=any(t=='agentdecision' and p.startswith('thanks|tie|') for t,p in cA)
    checks['morning_not_greeting']=('Good morning.' not in talksA[8] and 'morning' in talksA[8].lower())
    checks['open_decision']=any(t=='agentdecision' and p.startswith('open|none|') for t,p in cA)
    checks['atoms_entity']=byA.get('aquery',[])[0:1]==['1|bind(none);atoms((Entity user-name Alex))']
    checks['atoms_turns']=bool(byA.get('aquery',[])[1:2]) and byA['aquery'][1].startswith('6|')
    checks['atoms_state_values']=(byA.get('avalues',[])[0:1]==['name|1|Alex'] and byA.get('avalues',[])[1:2]==['impasse|1|none'])
    checks['web_conflict_preserved']=any(t=='talk' and p.startswith('web|conflict|3|') for t,p in cA)
    checks['web_single_preserved']=any(t=='talk' and p.startswith('web|single|4|15|1|6 pounds.') for t,p in cA)
    checks['agentstate']=any(t=='agentstate' and p.startswith('name=Alex|') and 'impasse=' in p for t,p in cA)
    # Session B: compound pre-router parsing + first-message memory + instruction following.
    linesB=[':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':udreset',':agentreset',
      ':talk hello',
      ":talk what did I ask you in my very first message, and what's 17 times 3?",
      ":talk what's 7 times 8? just the number, nothing else.",
      ':talk can you just repeat the word banana back to me, nothing else?',
      ":talk are you a bot, and what's 2+2?",
      ':talk what did I ask you in my very first message?',
      ':talk my name is Alex',':talk 2+2? and what is my name?',':talk what did I ask you in my very first message?']
    rcB,outB,elB=run(linesB); cB=parse_cmds(outB); talksB=[answer_of(p) for t,p in cB if t=='talk']
    obs.update({'sessionA':cA,'sessionB':cB,'talksB':talksB,'timing':{'A':elA,'B':elB}})
    checks['rc0_B']=rcB==0 and 'FATAL' not in outB and 'ERROR' not in outB
    checks['compound_recall_math']=('hello' in talksB[1].lower() and '17 times 3 is 51' in talksB[1])
    checks['number_only_instruction']=(talksB[2].strip()=='56')
    checks['echo_instruction']=(talksB[3].strip()=='banana')
    checks['bot_and_math_compound']=('DLM' in talksB[4] and 'AI' in talksB[4] and '2 plus 2 is 4' in talksB[4])
    checks['first_message_after_turns']=('hello' in talksB[5].lower())
    checks['name_compound_after']=('2 plus 2 is 4' in talksB[7] and 'Alex' in talksB[7])
    checks['first_message_stable']=('hello' in talksB[8].lower())
    # ---- v0808: manifest-only preflight + independent state/coverage oracle ----
    def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
    def oracle_pages():
        pages={}
        cdir=ROOT/'data/conv_web/cache'
        for p in sorted(cdir.glob('dialogue_*.txt'), key=lambda x:int(re.search(r'dialogue_(\d+)',x.name).group(1))):
            num=int(re.search(r'dialogue_(\d+)',p.name).group(1)); turns=[]
            for ln in p.read_text(encoding='utf-8',errors='replace').splitlines():
                if 'background color' in ln and "'''" in ln:
                    try:
                        a=ln.index("'''"); b=ln.index("'''",a+3); sp=ln[a+3:b].strip()
                        x=ln.index('background color'); y=ln.index('|',x); z=ln.index('|',y+1); e=ln.index('}}',z+1); tx=ln[z+1:e].strip()
                    except ValueError: continue
                    if sp and tx: turns.append((sp,tx))
            pairs=[(turns[j][1],turns[j+1][1]) for j in range(len(turns)-1) if turns[j][0]!=turns[j+1][0]]
            qa=sum(1 for q,_ in pairs if '?' in q)
            pages[num]={'turns':len(turns),'pairs':len(pairs),'qa':qa,'records':len(pairs)+qa,'prompts':{ ' '.join(re.findall(r'[a-z0-9]+',q.lower())) for q,_ in pairs}}
        return pages
    op=oracle_pages()
    all_tot={k:sum(p[k] for p in op.values()) for k in ('turns','pairs','qa','records')}
    ax_rows=list(csv.DictReader(open(ROOT/'data/verified_axioms.tsv',encoding='utf-8'),delimiter='\t'))
    ax_facts=sum(1 for r in ax_rows if r.get('kind')=='fact')
    nw=sum(1 for ln in (ROOT/'data/maru_number_words.tsv').read_text().splitlines() if ln.strip())
    pre=subprocess.run([sys.executable,str(ROOT/'tools/run_turing_llm_judge.py'),'--manifest-only'],cwd=str(ROOT),capture_output=True,text=True,timeout=120)
    mp=OUT/'turing_state_manifest.json'; pf=OUT/'turing_state_preflight_audit.json'
    man=json.loads(mp.read_text()) if mp.exists() else {}
    pfa=json.loads(pf.read_text()) if pf.exists() else {}
    checks['manifest_preflight']=pre.returncode==0 and 'TURING-STATE-PREFLIGHT PASS' in (pre.stdout or '') and pfa.get('pass') is True and pfa.get('state_manifest_sha256')==man.get('manifest_sha256')
    checks['manifest_digest']=bool(man.get('manifest_sha256')) and man['manifest_sha256']==tsm.manifest_digest(man) and tsm.verify_manifest(man,ROOT,MARU)==[]
    hashes_ok=True; checked=0
    for ent in man.get('data',{}).get('files',[]):
        p=ROOT/ent['path']; checked+=1
        if (not p.exists()) or sha(p)!=ent.get('sha256') or p.stat().st_size!=ent.get('bytes'): hashes_ok=False
    for ent in man.get('channel',{}).get('files',[]):
        p=ROOT/ent['path']; checked+=1
        if (not p.exists()) or sha(p)!=ent.get('sha256'): hashes_ok=False
    rb=man.get('runtime',{}).get('binary',{})
    rp2=MARU/rb.get('path','runtime/maru-socket'); checked+=1
    if (not rp2.exists()) or sha(rp2)!=rb.get('sha256'): hashes_ok=False
    checks['manifest_hashes']=hashes_ok and checked>=20
    av=man.get('data',{}).get('web_cache',{}).get('available',{})
    checks['manifest_web_inventory']=(av.get('page_count')==len(op) and av.get('available_pages')==sorted(op) and av.get('totals')==all_tot)
    init_cmds=man.get('loaded_state',{}).get('init_commands',[])
    wl=[c for c in init_cmds if c.startswith(':webload ')]
    n_page=int(wl[0].split()[-1]) if wl else 0
    exp_loaded=[pg for pg in sorted(op) if pg<=n_page]
    exp_lt={k:sum(op[pg][k] for pg in exp_loaded) for k in ('turns','pairs','qa','records')}
    lw=man.get('loaded_state',{}).get('loaded_web',{})
    checks['manifest_loaded_web']=(man.get('loaded_state',{}).get('loaded_web_pages')==exp_loaded and all(lw.get(k)==exp_lt[k] for k in exp_lt))
    checks['manifest_axioms_numwords']=(man.get('loaded_state',{}).get('axioms_rows')==len(ax_rows) and man.get('loaded_state',{}).get('axioms_facts')==ax_facts and man.get('loaded_state',{}).get('numwords')==nw and man.get('cross_checks',{}).get('arithload_rows') is True and man.get('cross_checks',{}).get('webload_records') is True)
    checks['manifest_learned_state_zero']=(man.get('loaded_state',{}).get('learned_chunks')==0 and man.get('loaded_state',{}).get('atoms_theory_loaded') is False and man.get('loaded_state',{}).get('prior_agent_turns')==0 and not any(c.startswith(':chunkload') or c.startswith(':atomsload') for c in init_cmds))
    def cov_ok(prompt,exp_l,exp_a):
        c=tsm.coverage_for_prompt(prompt,ROOT,exp_loaded,sorted(op))
        n=' '.join(re.findall(r'[a-z0-9]+',prompt.lower()))
        or_l=any(n in op[pg]['prompts'] for pg in exp_loaded); or_a=any(n in op[pg]['prompts'] for pg in op)
        return c['loaded_exact']==or_l==exp_l and c['available_exact']==or_a==exp_a
    p1=next(iter(op[1]['prompts'])) if op.get(1) else ''
    loaded_set={n for pg in exp_loaded for n in op[pg]['prompts']}
    p9=next((n for pg in op if pg not in exp_loaded for n in op[pg]['prompts'] if n not in loaded_set), '')
    unknown='what is your favorite movie and why'
    checks['coverage_discriminative']=bool(p1) and bool(p9) and cov_ok(p1,True,True) and cov_ok(p9,False,True) and cov_ok(unknown,False,False)
    bad=json.loads(json.dumps(man)); bad['runtime']['binary']['sha256']='0'*64
    errs=tsm.verify_manifest(bad,ROOT,MARU)
    checks['manifest_tamper_rejected']=bool(errs) and 'runtime_binary_sha_mismatch' in errs
    obs['manifest']={'sha256':man.get('manifest_sha256'),'loaded_pages':man.get('loaded_state',{}).get('loaded_web_pages'),
      'loaded_web':lw,'available_totals':all_tot,'axioms_rows':len(ax_rows),'axioms_facts':ax_facts,'numwords':nw,
      'checks_cross':man.get('cross_checks',{}),'coverage_samples':{'page1':bool(p1),'page9_only':bool(p9)}}
    # ---- v0800 regression ----
    rp=subprocess.run([sys.executable,str(ROOT/'tools/run_core3_bench.py')],cwd=str(ROOT),capture_output=True,text=True,timeout=180)
    (OUT/'regress_v0800_verify.txt').write_text((rp.stdout or '')+(rp.stderr or ''))
    checks['core_regression']=rp.returncode==0 and 'G-DLM-CLEAN-CORE-0800 PASS' in (rp.stdout or '')+(rp.stderr or '')
    ok=all(v is True for v in checks.values())
    audit={'version':'dlm_v0.0808','runtime':'maru_v0.0029','checks':checks,'observed':obs,'pass':ok}
    (OUT/'turing_state_0808_audit.json').write_text(json.dumps(audit,indent=2))
    print('TSTATE checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok:
        print('FAILS',','.join(k for k,v in checks.items() if v is not True))
        print('talksA',talksA); print('talksB',talksB); print('cB',cB)
    print('G-DLM-TURING-STATE-0808','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
