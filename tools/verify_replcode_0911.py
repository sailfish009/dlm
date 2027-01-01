#!/usr/bin/env python3
"""Independent verifier for DLM v0.0911 code retrieval integration."""
import hashlib,re,subprocess,sys
from pathlib import Path
from collections import Counter
R=Path('/research'); B=R/'dlm_v0.0910'; V=R/'dlm_v0.0911'
RQ=R/'models/replcode_requests_0004'; MP=R/'models/replcode_material_0002'; MP4=R/'models/replcode_material_0004'
checks=[]
def chk(n,ok,d=''):
 checks.append({'name':n,'ok':bool(ok),'detail':str(d)}); print(('PASS ' if ok else 'FAIL ')+n+' :: '+str(d))
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def parse(trace):
 out=[]
 for line in Path(trace).read_text().splitlines():
  m=re.match(r'^@@CMD \((.*)\)@@$',line.strip())
  if not m: continue
  s=m.group(1); tag,payload=(s.split(' ',1) if ' ' in s else (s,''))
  kv={}
  for part in payload.split('|'):
   if '=' in part:
    k,v=part.split('=',1); kv[k]=v
  out.append((tag,payload,kv))
 return out
try:
 r=subprocess.run(['sha256sum','-c','00-prereg-0911.sha256'],cwd=V,capture_output=True,text=True)
 chk('prereg_hashes_match',r.returncode==0,r.stdout.replace('\n','; '))
except Exception as e: chk('prereg_hashes_match',False,repr(e))
# base equality audit
try:
 allowed_modified={'README.md','channel_guide.lst','repl.sh'}
 allowed_new={'docs/release-0911.md','docs/release-0911-addendum.md','00-prereg-0911.sh','00-prereg-0911.out','00-prereg-0911.sha256',
  'src/dlm/cyclic_0911.l','src/dlm/nd_0911.l','src/dlm/search_0911.l','src/dlm/replcode_0911.l',
  'tools_replcode_smoke_0911.sh','out/smoke_cmds_0911.txt','out/smoke_0911.txt','out/eval_cmds_0911.txt',
  'out/eval_all_0911.txt','tools/verify_replcode_0911.py','verify_replcode_0911.sh','out/verify_0911.log','out/final_verify_0911.log',
  'assets/Screenshot_2027-01-01_18-33-31.png'}
 base={}
 for p in B.rglob('*'):
  if p.is_file(): base[p.relative_to(B).as_posix()]=sha(p)
 cur={}
 for p in V.rglob('*'):
  if p.is_file(): cur[p.relative_to(V).as_posix()]=sha(p)
 bad=[]; missing=[]; extras=[]
 for rel,h in base.items():
  if rel in allowed_modified: continue
  if rel not in cur: missing.append(rel)
  elif cur[rel]!=h: bad.append(rel)
 for rel in cur:
  if rel not in base and rel not in allowed_new: extras.append(rel)
 chg=cur.get('channel_guide.lst')!=base.get('channel_guide.lst')
 # channel guide should differ only by 4 appended lines
 base_lines=(B/'channel_guide.lst').read_text().splitlines()
 cur_lines=(V/'channel_guide.lst').read_text().splitlines()
 appended=cur_lines[len(base_lines):]
 ch_ok=(cur_lines[:len(base_lines)]==base_lines and appended==['src/dlm/cyclic_0911.l','src/dlm/nd_0911.l','src/dlm/search_0911.l','src/dlm/replcode_0911.l'])
 ok=(not bad and not missing and not extras and chg and ch_ok)
 chk('base_equality_v0_0910_and_only_approved_channel_append',ok,f'bad={bad[:2]} missing={missing[:2]} extras={extras[:2]} channel_ok={ch_ok}')
except Exception as e: chk('base_equality_v0_0910_and_only_approved_channel_append',False,repr(e))
# module hashes equal pinned source trees
try:
 pairs=[('src/dlm/cyclic_0911.l',R/'cyclic_v0.0001/tools/cyclic_0001.l'),
        ('src/dlm/nd_0911.l',R/'cyclicsearch_v0.0001/tools/nd_0001.l'),
        ('src/dlm/search_0911.l',R/'cyclicsearch_v0.0001/tools/search_0001.l'),
        ('src/dlm/replcode_0911.l',R/'replcode_v0.0005/tools/replcode_final_0005.l')]
 bad=[a for a,b in pairs if sha(V/a)!=sha(b)]
 ok=not bad and (V/'docs/release-0911.md').exists() and (V/'README.md').exists()
 chk('approved_modules_copied_from_pinned_experiments',ok,f'bad={bad}')
except Exception as e: chk('approved_modules_copied_from_pinned_experiments',False,repr(e))
# full-channel eval trace matches v5 and oracle
try:
 req=[l.split('\t',2) for l in (RQ/'requests_0004.tsv').read_text().splitlines()[1:] if l.strip()]
 ora={l.split('\t')[0]:l.split('\t') for l in (RQ/'oracle_0004.tsv').read_text().splitlines()[1:] if l.strip()}
 ev=parse(V/'out/eval_all_0911.txt')
 asks=[(t,p,kv) for t,p,kv in ev if t=='r5ask']
 v5text=(R/'replcode_v0.0005/out/eval_all_0005.txt').read_text()
 curtext=(V/'out/eval_all_0911.txt').read_text()
 c=Counter(); recall=0; tt=0; prov_bad=[]
 chunks=[l.split('\t') for l in (MP/'chunks_0002.tsv').read_text().splitlines()[1:] if l.strip()]
 for i,r in enumerate(req):
  o=ora[r[0]]; target=o[6] if len(o)>6 else ''
  t,p,kv=asks[i]; cs=[]
  for j in range(5):
   cid=kv.get(f'chunk{j}')
   if cid:
    cs.append(cid)
    if sha(kv.get(f'code_path{j}'))!=kv.get(f'code_sha{j}'): prov_bad.append((r[0],cid))
    row=[x for x in chunks if x[0]==cid]
    if not row or row[0][7]!=kv.get(f'code_sha{j}'): prov_bad.append((r[0],cid+':row'))
  if not cs: cat='correct_abstain' if not target else 'false_abstain'
  elif not target: cat='false_positive'
  elif cs[0]==target: cat='correct'
  else: cat='wrong_chunk'
  c[cat]+=1
  if target:
   tt+=1
   if target in cs: recall+=1
 ok=(len(asks)==134 and dict(c)=={'correct':122,'wrong_chunk':1,'false_abstain':6,'correct_abstain':5}
     and recall==123 and tt==129 and not prov_bad)
 chk('full_channel_dlm_repl_eval_matches_v5_oracle_and_provenance',ok,f'counts={dict(c)} recall={recall}/{tt} prov_bad={prov_bad[:2]}')
 chk('full_channel_trace_byte_equal_to_v5_trace',curtext==v5text,'byte equality')
except Exception as e: chk('full_channel_dlm_repl_eval_matches_v5_oracle_and_provenance',False,repr(e))
# controls cert/assum/budget
try:
 ev=parse(V/'out/eval_all_0911.txt')
 cert=[kv for t,p,kv in ev if t=='r5certtest']
 ass=[kv for t,p,kv in ev if t=='r5assumtest']
 st=[kv for t,p,kv in ev if t=='r5start']; rs=[kv for t,p,kv in ev if t=='r5resume']
 ok=(cert and cert[0].get('candidate')=='valid' and cert[0].get('nu')=='valid' and cert[0].get('mu')=='invalid'
     and ass and ass[0].get('isolated')=='1'
     and st and st[0].get('status')=='running' and st[0].get('answers')=='0'
     and rs and rs[0].get('status')=='exhausted' and rs[0].get('answers')=='5')
 chk('certificate_branch_isolation_budget_resume_controls',ok,f'cert={ok}')
except Exception as e: chk('certificate_branch_isolation_budget_resume_controls',False,repr(e))
# anti-hardcode/oracle/no DLM core semantic change
try:
 mod=(V/'src/dlm/replcode_0911.l').read_text()
 code='\n'.join(l for l in mod.splitlines() if not l.strip().startswith(';')).lower()
 forbid=['oracle','requests_0004','rc4_','req_json','req_shlex','chunk_0283','chunk_0612']
 ok=(not any(x in code for x in forbid) and (V/'docs/release-0911.md').exists()
     and 'extractive' in (V/'docs/release-0911.md').read_text().lower())
 chk('runtime_no_oracle_or_request_hardcoding_release_limits_documented',ok,'runtime generic; extractive/mixed limits documented')
except Exception as e: chk('runtime_no_oracle_or_request_hardcoding_release_limits_documented',False,repr(e))
fails=[c['name'] for c in checks if not c['ok']]
print(f"checks {sum(1 for c in checks if c['ok'])} / {len(checks)} fails {fails}")
print('G-DLM-V00911-REPLCODE PASS' if not fails else 'G-DLM-V00911-REPLCODE FAIL')
sys.exit(0 if not fails else 1)
