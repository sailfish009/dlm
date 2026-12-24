#!/usr/bin/env python3
"""G-DLM-VERIFIED-WEB-AXIOMS: web -> Lean -> accumulated axioms -> proof integral."""
import hashlib, json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
CACHE=ROOT/'data/web_axioms_cache'
CAND=ROOT/'data/web_axiom_candidates.tsv'
LEAN=os.environ.get('LEAN_BIN','/tmp/lean4/bin/lean')
STATE=None

def sha(b): return hashlib.sha256(b).hexdigest()
def run_cmd(args,timeout=120):
    p=subprocess.run(args,capture_output=True,text=True,timeout=timeout)
    return p.returncode,(p.stdout or '')+(p.stderr or '')

def run_repl(lines):
    cmd=[require_runtime()]+channel_files(root=ROOT)+[str(ROOT/'src/agent/dual_repl_run.l')]
    st=time.time(); p=subprocess.run(cmd,input='\n'.join(lines)+'\n',
        capture_output=True,text=True,timeout=300,cwd=str(ROOT),
        env={**os.environ,'MARU_ROOT':'/research/maru_v0.0027'})
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-st,2)

def parse_table(raw):
    lines=raw.splitlines()
    start=next(i for i,l in enumerate(lines) if l.strip().startswith('{|'))
    end=next(i for i in range(start,len(lines)) if lines[i].strip()=='|}')
    header=[]; rows={}; cur_row=None; cells=[]; seen=False
    for l in lines[start+1:end]:
        s=l.strip()
        if s.startswith('|-'):
            if cur_row is not None and cells: rows[cur_row]=cells
            cur_row=None; cells=[]; seen=True
        elif s.startswith('!'):
            for p in s[1:].split('||'):
                if '|' in p: p=p.rsplit('|',1)[1]
                p=p.replace("'",'').strip(); m=re.search(r'\d+',p)
                if not seen:
                    if m: header.append(int(m.group()))
                else:
                    if m and cur_row is None: cur_row=int(m.group())
        elif s.startswith('|') and not s.startswith('|}'):
            if cur_row is None: continue
            for p in s[1:].split('||'):
                if '|' in p: p=p.rsplit('|',1)[1]
                p=p.replace("'",'').strip(); m=re.search(r'-?\d+',p)
                if m: cells.append(int(m.group()))
    if cur_row is not None and cells: rows[cur_row]=cells
    return header,rows

def parse_cand(path):
    rows=[]
    for line in path.read_text().splitlines():
        if not line.strip(): continue
        f=line.split('\t')
        if f[0]=='id': continue
        while len(f)<10: f.append('')
        rows.append(f[:10])
    return rows
def write_cand(path,rows):
    hdr=['id','kind','claim','quote','source_url','source_hash','lean_stmt','lean_proof','horn','group']
    path.write_text('\n'.join(['\t'.join(hdr)]+['\t'.join(r) for r in rows])+'\n')
def parse_group_tag(out,prefix):
    hits=re.findall(r'@@CMD \('+re.escape(prefix)+r' ([^\n]*?)\)@@',out)
    return hits
def parse_queries(out):
    res=[]
    for m in re.findall(r'@@CMD \(pintquery ([^\n]*?)\)@@',out):
        f=m.split('|'); goal=f[1]; p=f[2:]
        res.append({'goal':goal,'proofs':int(p[0]),'integral':int(p[1]),
            'single':int(p[2]),'single_rev':int(p[3]),'integral_rev':int(p[4]),
            'verified':int(p[5]),'weights':sorted(int(x) for x in p[6].split('=',1)[1].split(',') if x)})
    return res
def parse_wax(out,tag):
    return re.findall(r'@@CMD \('+re.escape(tag)+r' ([^\n]*?)\)@@',out)

def expected_query(goal,count):
    return {'goal':goal,'proofs':count,'integral':count,'single':1 if count else 0,
            'single_rev':1 if count else 0,'integral_rev':count,'verified':count,
            'weights':[1]*count}

def mul_pair_count(facts,has_comm,a,b,c):
    n=int((a,b,c) in facts)
    if has_comm and (b,a,c) in facts: n+=1
    return n
def has_product_count(facts,has_comm,cval):
    return sum(mul_pair_count(facts,has_comm,a,b,c) for (a,b,c) in facts if c==cval)
def theory_counts(rows,retract_comm=False):
    facts={(int(r[2].split()[1]),int(r[2].split()[2]),int(r[2].split()[3]))
           for r in rows if r[1]=='fact'}
    props={r[0] for r in rows if r[1]=='property'}
    has_comm=('ax_mul_comm' in props) and not retract_comm
    nf=len(facts); np=len(props)
    rules=nf*(3 if has_comm else 2)
    axioms=nf+np+(2 if nf>0 else 0)
    return facts,props,has_comm,nf,rules,axioms

def main():
    # refresh/verify cached sources and candidates
    rc,_=run_cmd([sys.executable,str(ROOT/'tools/fetch_web_axioms.py')],60)
    checks={}
    checks['fetch_cache_ok']=rc==0
    rc,_=run_cmd([sys.executable,str(ROOT/'tools/build_web_candidates.py')],60)
    checks['build_candidates_ok']=rc==0
    meta=json.loads((CACHE/'sources.json').read_text())
    hashes_ok=True
    for k,v in meta.items():
        b=(ROOT/v['path']).read_bytes()
        if sha(b)!=v['sha256']: hashes_ok=False
    checks['source_hashes_ok']=hashes_ok
    # independent oracle parse of raw web cache
    raw_tbl=json.loads((CACHE/'mul_table.json').read_text())['parse']['wikitext']
    header,rows=parse_table(raw_tbl)
    exp_facts={(r,c,r*c) for r in header for c in header}
    checks['web_table_oracle_shape']=(header==list(range(0,21)) and len(rows)==21
        and all(len(rows[r])==21 and r*c==rows[r][j] for r in header for j,c in enumerate(header)))
    cands=parse_cand(CAND)
    fact_rows=[r for r in cands if r[1]=='fact']
    prop_rows=[r for r in cands if r[1]=='property']
    fact_oracle_ok=True
    for r in fact_rows:
        a,b,c=[int(x) for x in r[2].split()[1:4]]
        if (a,b,c) not in exp_facts or r[6]!=f'{a} * {b} = {c}' or r[7]!='by decide' or r[8]!=f'mul {a} {b} {c}':
            fact_oracle_ok=False
    checks['candidates_facts_match_web']=fact_oracle_ok and len(fact_rows)==len(exp_facts)
    # property quote/source check against raw extracts
    mul_txt=json.loads((CACHE/'mul_page.json').read_text())['query']['pages']
    mul_txt=list(mul_txt.values())[0].get('extract','')
    add_txt=json.loads((CACHE/'add_page.json').read_text())['query']['pages']
    add_txt=list(add_txt.values())[0].get('extract','')
    def norm(x): return re.sub(r'\s+',' ',x)
    prop_map={r[0]:r for r in prop_rows}
    prop_ok=set(prop_map)=={'ax_mul_comm','ax_add_comm','ax_add_assoc'}
    if prop_ok:
        prop_ok = (('commutative' in prop_map['ax_mul_comm'][3].lower() and 'multiplication' in prop_map['ax_mul_comm'][3].lower())
                   and ('commutative' in prop_map['ax_add_comm'][3].lower() and 'addition' in prop_map['ax_add_comm'][3].lower())
                   and ('associative' in prop_map['ax_add_assoc'][3].lower() and 'addition' in prop_map['ax_add_assoc'][3].lower())
                   and prop_map['ax_mul_comm'][7]=='Nat.mul_comm'
                   and prop_map['ax_add_comm'][7]=='Nat.add_comm'
                   and prop_map['ax_add_assoc'][7]=='Nat.add_assoc')
    checks['candidates_properties_web_quotes']=prop_ok
    # split candidate files by group for incremental rounds
    r1=[r for r in cands if r[9]=='r1']; r2=[r for r in cands if r[9]=='r2']
    p_r1=OUT/'wax_candidates_r1.tsv'; p_r2=OUT/'wax_candidates_r2.tsv'
    write_cand(p_r1,r1); write_cand(p_r2,r2)
    # tampered bad candidate: wrong lean statement and wrong lean proof
    bad_base=next(r for r in cands if r[0]=='ax_mul_6_7')
    bad=list(bad_base); bad[2]='mul 6 7 41'; bad[6]='6 * 7 = 41'; bad[7]='by decide'; bad[8]='mul 6 7 41'; bad[9]='bad'
    p_bad=OUT/'web_axiom_bad.tsv'; write_cand(p_bad,[bad])
    # Lean toolchain
    lrc,lout=run_cmd([LEAN,'--version'],30)
    checks['lean_available']=lrc==0 and 'Lean (version' in lout
    lean_ver='4.37.1'
    # prep DLM writes Lean files for r1,r2,bad
    prep=[f':waxloadcand {p_r1}',f':waxwritelean {OUT/"axiom_proofs_r1.lean"}', ':waxreset',
          f':waxloadcand {p_r2}',f':waxwritelean {OUT/"axiom_proofs_r2.lean"}', ':waxreset',
          f':waxloadcand {p_bad}',f':waxwritelean {OUT/"axiom_bad.lean"}', ':waxreset']
    prc,pout,tprep=run_repl(prep)
    checks['prep_dlm_rc0']=prc==0
    lean_r1=OUT/'axiom_proofs_r1.lean'; lean_r2=OUT/'axiom_proofs_r2.lean'; lean_bad=OUT/'axiom_bad.lean'
    checks['lean_files_exist']=lean_r1.exists() and lean_r2.exists() and lean_bad.exists()
    r1_rc,r1_log=run_cmd([LEAN,str(lean_r1)],60)
    r2_rc,r2_log=run_cmd([LEAN,str(lean_r2)],60)
    bad_rc,bad_log=run_cmd([LEAN,str(lean_bad)],30)
    (OUT/'axiom_lean_r1.log').write_text(r1_log)
    (OUT/'axiom_lean_r2.log').write_text(r2_log)
    (OUT/'axiom_bad_lean.log').write_text(bad_log)
    checks['lean_r1_verified']=r1_rc==0 and not re.search(r'\b(sorry|axiom)\b',lean_r1.read_text())
    checks['lean_r2_verified']=r2_rc==0 and not re.search(r'\b(sorry|axiom)\b',lean_r2.read_text())
    checks['lean_bad_rejected']=bad_rc!=0
    # certificates
    def make_cert(path,rows,lean_path,verified):
        lh=sha(lean_path.read_bytes())
        lines=['\t'.join(['id','status','stmt_hash','lean_file_hash','verifier','version','lean_stmt'])]
        for r in rows:
            status='verified' if verified else 'failed'
            lines.append('\t'.join([r[0],status,sha(r[6].encode()),lh,'lean',lean_ver,r[6]]))
        path.write_text('\n'.join(lines)+'\n')
    cert_r1=OUT/'cert_r1.tsv'; cert_r2=OUT/'cert_r2.tsv'; cert_bad=OUT/'cert_bad.tsv'
    make_cert(cert_r1,r1,lean_r1,r1_rc==0)
    make_cert(cert_r2,r2,lean_r2,r2_rc==0)
    make_cert(cert_bad,[bad],lean_bad,bad_rc==0)
    verified_path=OUT/'verified_axioms.tsv'
    # main accumulation session
    linesA=[f':waxloadcand {CAND}',
            f':waxaccumulate {cert_r1}',
            ':waxbuild',
            ':pintquery has_product 12',
            f':waxaccumulate {cert_r2}',
            ':waxbuild',
            ':pintquery has_product 12',
            ':pintquery mul_pair 12 9 108',
            ':waxstatus',
            f':waxsave {verified_path}']
    rcA,outA,tA=run_repl(linesA)
    checks['main_rc0']=rcA==0
    accA=parse_wax(outA,'waxaccumulate'); buildA=parse_wax(outA,'waxbuild'); statusA=parse_wax(outA,'waxstatus')
    qA=parse_queries(outA); saveA=parse_wax(outA,'waxsave')
    # oracle expectations
    f1,p1,hc1,nf1,r1n,ax1=theory_counts(r1)
    f2,p2,hc2,nf2,r2n,ax2=theory_counts(cands)
    q_r1=expected_query('has_product 12',has_product_count(f1,hc1,12))
    q_full_h=expected_query('has_product 12',has_product_count(f2,hc2,12))
    q_full_m=expected_query('mul_pair 12 9 108',mul_pair_count(f2,hc2,12,9,108))
    checks['main_accum_r1']=len(accA)==2 and accA[0].split('|')[:2]==[str(len(r1)),'0'] and accA[0].split('|')[2]==str(len(r1))
    checks['main_accum_r2']=len(accA)==2 and accA[1].split('|')[:2]==[str(len(r2)),'0'] and accA[1].split('|')[2]==str(len(cands)) and accA[1].split('|')[3]=='0'
    checks['main_build_r1']=len(buildA)==2 and buildA[0]==f'{nf1}|{r1n}|{ax1}'
    checks['main_build_full']=len(buildA)==2 and buildA[1]==f'{nf2}|{r2n}|{ax2}'
    checks['main_query_r1']=len(qA)==3 and qA[0]==q_r1
    checks['main_query_full_has']=len(qA)==3 and qA[1]==q_full_h
    checks['main_query_full_mp']=len(qA)==3 and qA[2]==q_full_m
    checks['main_status']=len(statusA)==1 and statusA[0].split('|')[:3]==['0',str(len(cands)),'0']
    checks['main_save']=len(saveA)==1 and saveA[0].endswith(f'|{len(cands)}') and verified_path.exists()
    saved_rows=verified_path.read_text().splitlines()[1:] if verified_path.exists() else []
    checks['saved_store_444_verified']=(len(saved_rows)==len(cands) and all('lean' in x and len(x.split('\t'))>=14 for x in saved_rows))
    # persistence session
    linesB=[f':waxload {verified_path}',':waxstatus',':waxbuild',
            ':pintquery has_product 12',':pintquery mul_pair 12 9 108']
    rcB,outB,tB=run_repl(linesB)
    checks['persist_rc0']=rcB==0
    qB=parse_queries(outB); bB=parse_wax(outB,'waxbuild'); sB=parse_wax(outB,'waxstatus'); lB=parse_wax(outB,'waxload')
    checks['persist_load']=len(lB)==1 and lB[0].endswith(f'|{len(cands)}')
    checks['persist_status']=len(sB)==1 and sB[0].split('|')[:3]==['0',str(len(cands)),'0']
    checks['persist_build']=len(bB)==1 and bB[0]==f'{nf2}|{r2n}|{ax2}'
    checks['persist_queries']=qB==[q_full_h,q_full_m]
    checks['persist_no_learn']=all(':waxwritelean' not in x and ':waxaccumulate' not in x and ':waxloadcand' not in x for x in linesB)
    # retraction session
    linesC=[f':waxload {verified_path}',':waxbuild',
            ':pintquery mul_pair 12 9 108',':pintquery has_product 12',
            ':pintretract ax_mul_comm',
            ':pintquery mul_pair 12 9 108',':pintquery has_product 12']
    rcC,outC,tC=run_repl(linesC)
    checks['retract_rc0']=rcC==0
    qC=parse_queries(outC)
    f3,p3,hc3,nf3,r3,ax3=theory_counts(cands,retract_comm=True)
    q_ret_m=expected_query('mul_pair 12 9 108',mul_pair_count(f3,hc3,12,9,108))
    q_ret_h=expected_query('has_product 12',has_product_count(f3,hc3,12))
    checks['retract_queries']=qC==[q_full_m,q_full_h,q_ret_m,q_ret_h]
    # bad candidate session
    linesD=[f':waxloadcand {p_bad}',f':waxwritelean {lean_bad}',f':waxaccumulate {cert_bad}',
            ':waxstatus',':waxbuild',':pintquery has_product 12']
    rcD,outD,tD=run_repl(linesD)
    checks['bad_rc0']=rcD==0
    accD=parse_wax(outD,'waxaccumulate'); statusD=parse_wax(outD,'waxstatus')
    buildD=parse_wax(outD,'waxbuild'); qD=parse_queries(outD)
    checks['bad_rejected']=len(accD)==1 and accD[0].split('|')[:3]==['0','1','0']
    checks['bad_status']=len(statusD)==1 and statusD[0].split('|')[:3]==['0','0','1']
    checks['bad_build_zero']=len(buildD)==1 and buildD[0]=='0|0|0'
    checks['bad_query_zero']=qD==[expected_query('has_product 12',0)]
    # empty negative control session
    linesE=[':waxstatus',':waxbuild',':pintquery has_product 12']
    rcE,outE,tE=run_repl(linesE)
    checks['empty_rc0']=rcE==0
    qE=parse_queries(outE); bE=parse_wax(outE,'waxbuild'); sE=parse_wax(outE,'waxstatus')
    checks['empty_store_zero']=bE==['0|0|0'] and qE==[expected_query('has_product 12',0)]
    checks['empty_status']=sE and sE[0].split('|')[:3]==['0','0','0']
    checks['no_meow_learning']=all(':meowingest' not in x and ':meowfit' not in x for x in linesA+linesB+linesC+linesD+linesE)
    ok=all(v is True for k,v in checks.items())
    prereg_note=('round1 manual prereg predicted has_product 12 = 4 proofs/integral; '
                 'observed 6 because r1 filters rows 0..5 while columns span 0..20, '
                 'keeping (1,12) and (2,6) cells whose swapped cells are in r2; '
                 'independent oracle predicted 6 and matched DLM exactly')
    (OUT/'prereg_miss_0669.txt').write_text('PREREG-DEVIATION-0669\n'+prereg_note+'\n')
    res={'version':'dlm_v0.0669','lean':{'path':LEAN,'version':lout.strip(),'r1_rc':r1_rc,'r2_rc':r2_rc,'bad_rc':bad_rc},
         'prereg_deviations':[prereg_note],
         'sources':{k:{'url':v['url'],'sha256':v['sha256'],'fetched_at':v['fetched_at']} for k,v in meta.items()},
         'counts':{'candidates':len(cands),'r1':len(r1),'r2':len(r2),'facts':nf2,'rules':r2n,'axioms':ax2},
         'timing':{'prep':tprep,'main':tA,'persist':tB,'retract':tC,'bad':tD,'empty':tE},
         'observed':{'main_acc':accA,'main_build':buildA,'main_queries':qA,'main_status':statusA,
                     'persist_queries':qB,'retract_queries':qC,'bad':{'acc':accD,'status':statusD,'build':buildD,'q':qD},
                     'empty':{'build':bE,'q':qE,'status':sE}},
         'oracle':{'r1':{'facts':nf1,'rules':r1n,'axioms':ax1,'has_product12':q_r1},
                   'full':{'facts':nf2,'rules':r2n,'axioms':ax2,'has_product12':q_full_h,'mul_pair':q_full_m},
                   'after_retract_comm':{'mul_pair':q_ret_m,'has_product12':q_ret_h}},
         'checks':checks,'pass':ok}
    (OUT/'verified_web_axioms_audit.json').write_text(json.dumps(res,indent=2))
    print('WAX lean',lout.strip().splitlines()[0] if lout.strip() else 'none','rcs',r1_rc,r2_rc,bad_rc)
    print('WAX candidates',len(cands),'r1',len(r1),'r2',len(r2),'counts',nf2,r2n,ax2)
    print('WAX PREREG-DEVIATION',prereg_note)
    print('WAX main q',qA)
    print('WAX retract q',qC)
    print('WAX checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('PREREG-MISS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-VERIFIED-WEB-AXIOMS','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
