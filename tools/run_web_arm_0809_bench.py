#!/usr/bin/env python3
"""G-DLM-WEB-ARM-0809: 8-page vs 10-page web corpus arms under state manifest."""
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

    # ---- v0809: arm A (8 pages) vs arm B (10 pages) under manifest ----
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
            ans={' '.join(re.findall(r'[a-z0-9]+',q.lower())):r for q,r in pairs}
            pages[num]={'turns':len(turns),'pairs':len(pairs),'qa':qa,'records':len(pairs)+qa,
                        'prompts':set(ans),'answers':ans,'raw_prompts':[q for q,_ in pairs]}
        return pages
    op=oracle_pages(); all_tot={k:sum(p[k] for p in op.values()) for k in ('turns','pairs','qa','records')}
    ax_rows=list(csv.DictReader(open(ROOT/'data/verified_axioms.tsv',encoding='utf-8'),delimiter='\t'))
    ax_facts=sum(1 for r in ax_rows if r.get('kind')=='fact')
    nw=sum(1 for ln in (ROOT/'data/maru_number_words.tsv').read_text().splitlines() if ln.strip())
    arm_man={}; arm_pre={}; arm_rc={}
    for n in (8,10):
        mp=OUT/f'arm{n}_manifest.json'; pf=OUT/f'arm{n}_preflight.json'
        r=subprocess.run([sys.executable,str(ROOT/'tools/run_turing_llm_judge.py'),'--manifest-only','--web-pages',str(n),
                          '--manifest-out',str(mp),'--preflight-out',str(pf)],cwd=str(ROOT),capture_output=True,text=True,timeout=120)
        arm_rc[n]=r.returncode
        arm_man[n]=json.loads(mp.read_text()) if mp.exists() else {}
        arm_pre[n]=json.loads(pf.read_text()) if pf.exists() else {}
    checks['arm8_preflight']=(arm_rc[8]==0 and arm_pre[8].get('pass') is True and arm_pre[8].get('state_manifest_sha256')==arm_man[8].get('manifest_sha256'))
    checks['arm10_preflight']=(arm_rc[10]==0 and arm_pre[10].get('pass') is True and arm_pre[10].get('state_manifest_sha256')==arm_man[10].get('manifest_sha256'))
    checks['arm_manifests_differ']=arm_man[8].get('manifest_sha256')!=arm_man[10].get('manifest_sha256')
    checks['arm_manifest_verify']=all(arm_man[n].get('manifest_sha256')==tsm.manifest_digest(arm_man[n]) and tsm.verify_manifest(arm_man[n],ROOT,MARU)==[] for n in (8,10))
    checks['arm_available_inventory']=all(arm_man[n].get('data',{}).get('web_cache',{}).get('available',{}).get('page_count')==len(op) and arm_man[n].get('data',{}).get('web_cache',{}).get('available',{}).get('totals')==all_tot for n in (8,10))
    def loaded_expect(pages):
        return {k:sum(op[p][k] for p in pages) for k in ('turns','pairs','qa','records')}
    exp8=[p for p in sorted(op) if p<=8]; exp10=sorted(op)
    lw8=arm_man[8].get('loaded_state',{}).get('loaded_web',{}); lw10=arm_man[10].get('loaded_state',{}).get('loaded_web',{})
    checks['arm8_loaded_web']=(arm_man[8].get('loaded_state',{}).get('loaded_web_pages')==exp8 and all(lw8.get(k)==loaded_expect(exp8)[k] for k in ('turns','pairs','qa','records')) and arm_man[8].get('loaded_state',{}).get('unloaded_web_pages')==[p for p in sorted(op) if p not in exp8] and arm_man[8].get('loaded_state',{}).get('unloaded_web_records')==sum(op[p]['records'] for p in op if p not in exp8))
    checks['arm10_loaded_web']=(arm_man[10].get('loaded_state',{}).get('loaded_web_pages')==exp10 and all(lw10.get(k)==all_tot[k] for k in ('turns','pairs','qa','records')) and arm_man[10].get('loaded_state',{}).get('unloaded_web_pages')==[] and arm_man[10].get('loaded_state',{}).get('unloaded_web_records')==0)
    checks['arm_axioms_numwords']=all(arm_man[n].get('loaded_state',{}).get('axioms_rows')==len(ax_rows) and arm_man[n].get('loaded_state',{}).get('axioms_facts')==ax_facts and arm_man[n].get('loaded_state',{}).get('numwords')==nw and all(arm_man[n].get('cross_checks',{}).values()) for n in (8,10))
    checks['arm_learned_state_zero']=all(arm_man[n].get('loaded_state',{}).get('learned_chunks')==0 and arm_man[n].get('loaded_state',{}).get('atoms_theory_loaded') is False and arm_man[n].get('loaded_state',{}).get('prior_agent_turns')==0 for n in (8,10))
    hashes_ok=True; checked=0
    for n in (8,10):
        man=arm_man[n]
        for ent in man.get('data',{}).get('files',[]):
            p=ROOT/ent['path']; checked+=1
            if (not p.exists()) or sha(p)!=ent.get('sha256'): hashes_ok=False
        for ent in man.get('channel',{}).get('files',[]):
            p=ROOT/ent['path']; checked+=1
            if (not p.exists()) or sha(p)!=ent.get('sha256'): hashes_ok=False
        rb=man.get('runtime',{}).get('binary',{}); rp2=MARU/rb.get('path','runtime/maru-socket'); checked+=1
        if (not rp2.exists()) or sha(rp2)!=rb.get('sha256'): hashes_ok=False
    checks['arm_manifest_hashes']=hashes_ok and checked>=40
    p1=sorted(op[1]['prompts'])[0]
    p8=sorted(op[8]['prompts'])[0]
    loaded8={n for pg in exp8 for n in op[pg]['prompts']}
    p9=next((q for pg in (9,10) if pg in op for q in sorted(op[pg]['prompts']) if q not in loaded8), '')
    p10=next((q for q in sorted(op[10]['prompts']) if q not in loaded8), '') if 10 in op else ''
    unknown='what is your favorite movie and why'
    def c_arm(prompt,loaded_pages):
        c=tsm.coverage_for_prompt(prompt,ROOT,loaded_pages,sorted(op))
        n=' '.join(re.findall(r'[a-z0-9]+',prompt.lower()))
        return c, any(n in op[pg]['prompts'] for pg in loaded_pages), any(n in op[pg]['prompts'] for pg in op)
    c8p1=c_arm(p1,exp8); c8p9=c_arm(p9,exp8); c10p1=c_arm(p1,exp10); c10p9=c_arm(p9,exp10); c8u=c_arm(unknown,exp8); c10u=c_arm(unknown,exp10)
    checks['coverage_arm8']=(c8p1[0]['loaded_exact'] is True and c8p9[0]['loaded_exact'] is False and c8p9[0]['available_exact'] is True and c8p9[1] is False and c8p9[2] is True and c8u[0]['loaded_exact'] is False and c8u[0]['available_exact'] is False)
    checks['coverage_arm10']=(c10p1[0]['loaded_exact'] is True and c10p9[0]['loaded_exact'] is True and c10p9[0]['available_exact'] is True and c10p9[1] is True and c10p9[2] is True and c10u[0]['loaded_exact'] is False and c10u[0]['available_exact'] is False)
    bad=json.loads(json.dumps(arm_man[10])); bad['runtime']['binary']['sha256']='0'*64
    errs=tsm.verify_manifest(bad,ROOT,MARU)
    checks['manifest_tamper_rejected']=bool(errs) and 'runtime_binary_sha_mismatch' in errs
    probe_prompts=[p1,p8,p9,p10,unknown]
    arm_talks={}; arm_pls={}; arm_webstatus={}; arm_rcs={}
    for n in (8,10):
        lines=[':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',f':webload {n}',':udreset',':webstatus']
        lines += [':talk '+q for q in probe_prompts]
        lines += [':webstatus']
        rc,out,el=run(lines); arm_rcs[n]=rc
        cs=parse_cmds(out); tl=[answer_of(p) for t,p in cs if t=='talk']; pls=[p for t,p in cs if t=='talk']
        ws=[p for t,p in cs if t=='webstatus']
        arm_talks[n]=tl; arm_pls[n]=pls; arm_webstatus[n]=ws
    checks['arm_rc0']=all(arm_rcs[n]==0 for n in (8,10))
    checks['arm8_page1_page8_hit']=bool(len(arm_pls[8])>=2 and arm_pls[8][0].startswith('web|') and arm_pls[8][1].startswith('web|'))
    checks['arm8_page9_page10_miss']=bool(len(arm_pls[8])>=4 and not arm_pls[8][2].startswith('web|') and not arm_pls[8][3].startswith('web|'))
    exp9res=op[9]['answers'][p9]; exp10res=op[10]['answers'][p10]
    def core_ans(x): return re.sub(r'\s*\(web page .*?proof 1\)\s*$','',x).strip()
    checks['arm10_page9_page10_hit']=bool(len(arm_pls[10])>=4 and arm_pls[10][2].startswith('web|single|9|') and arm_pls[10][3].startswith('web|single|10|') and '(web page 9,' in arm_talks[10][2] and '(web page 10,' in arm_talks[10][3] and core_ans(arm_talks[10][2])==exp9res.strip() and core_ans(arm_talks[10][3])==exp10res.strip())
    checks['arm10_page1_page8_hit']=bool(len(arm_pls[10])>=2 and arm_pls[10][0].startswith('web|') and arm_pls[10][1].startswith('web|') and arm_talks[10][0]==arm_talks[8][0] and arm_talks[10][1]==arm_talks[8][1])
    def ws_ok(ws,n,exp_tot):
        if not ws: return False
        q=ws[0].split('|')
        return len(q)>4 and q[0]==str(n) and int(q[2])==exp_tot['pairs'] and int(q[3])==exp_tot['qa'] and int(q[4])==exp_tot['records']
    checks['arm8_webstatus_oracle']=ws_ok(arm_webstatus[8],len(exp8),loaded_expect(exp8))
    checks['arm10_webstatus_oracle']=ws_ok(arm_webstatus[10],len(exp10),all_tot)
    v8_prompts=json.loads((ROOT/'data/turing_prompts_0808.json').read_text())
    replay={}
    for n in (8,10):
        lines=[':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',f':webload {n}',':udreset']
        lines += [':talk '+q for q in v8_prompts]
        rc,out,el=run(lines); cs=parse_cmds(out)
        replay[n]={'rc':rc,'payloads':[p for t,p in cs if t=='talk'],
                   'answers':[answer_of(p) for t,p in cs if t=='talk']}
    checks['v8_prompts_coverage_zero_both']=bool(len(v8_prompts)==8 and all(not tsm.coverage_for_prompt(q,ROOT,exp8,sorted(op))['loaded_exact'] and not tsm.coverage_for_prompt(q,ROOT,exp10,sorted(op))['loaded_exact'] and not tsm.coverage_for_prompt(q,ROOT,exp8,sorted(op))['available_exact'] for q in v8_prompts))
    checks['v8_prompt_replay_identical']=bool(replay[8]['rc']==0 and replay[10]['rc']==0 and replay[8]['payloads']==replay[10]['payloads'])
    obs['arms']={'manifest_digests':{str(n):arm_man[n].get('manifest_sha256') for n in (8,10)},
      'loaded_web':{'8':lw8,'10':lw10},'available_totals':all_tot,
      'probe_prompts':{'page1':p1,'page8':p8,'page9':p9,'page10':p10,'unknown':unknown},
      'probe_talks':{str(n):arm_talks[n] for n in (8,10)},
      'webstatus':{str(n):arm_webstatus[n] for n in (8,10)},
      'v8_replay':{str(n):replay[n]['answers'] for n in (8,10)}}
    # ---- v0800 regression ----
    rp=subprocess.run([sys.executable,str(ROOT/'tools/run_core3_bench.py')],cwd=str(ROOT),capture_output=True,text=True,timeout=180)
    (OUT/'regress_v0800_verify.txt').write_text((rp.stdout or '')+(rp.stderr or ''))
    checks['core_regression']=rp.returncode==0 and 'G-DLM-CLEAN-CORE-0800 PASS' in (rp.stdout or '')+(rp.stderr or '')
    ok=all(v is True for v in checks.values())
    audit={'version':'dlm_v0.0809','runtime':'maru_v0.0029','checks':checks,'observed':obs,'pass':ok}
    (OUT/'web_arm_0809_audit.json').write_text(json.dumps(audit,indent=2))
    print('WARM checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok:
        print('FAILS',','.join(k for k,v in checks.items() if v is not True))
        print('talksA',talksA); print('talksB',talksB); print('cB',cB)
    print('G-DLM-WEB-ARM-0809','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
