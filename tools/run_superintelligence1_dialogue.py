#!/usr/bin/env python3
"""Run a local Superintelligence-1 model (CPU) conversing with DLM REPL."""
import argparse, json, os, re, select, subprocess, sys, time
from pathlib import Path
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer
ROOT=Path(__file__).resolve().parents[1]
MARU=Path('/research/maru_v0.0034')
MODEL_DIR=Path('/research/models/Superintelligence-1')
sys.path.insert(0,str(MODEL_DIR))
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)

class DLM:
    def __init__(self):
        maru=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
        chan=[str(ROOT/l.strip()) for l in (ROOT/'channel_grammar.lst').read_text().splitlines() if l.strip()]
        env=dict(os.environ); env['MARU_ROOT']=str(MARU)
        self.p=subprocess.Popen([str(MARU/'runtime/maru-socket')]+maru+chan+[str(ROOT/'src/agent/run_grammar.l')],
            stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,bufsize=1,cwd=str(ROOT),env=env)
        self._wait_ready()
        for cmd in [':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':webload 10',':udreset',':pevent I ate leftover pizza this morning']:
            self.cmd(cmd)
    def _readline(self,timeout=30):
        r,_,_=select.select([self.p.stdout],[],[],timeout)
        return self.p.stdout.readline() if r else ''
    def _wait_ready(self):
        end=time.time()+30
        while time.time()<end:
            ln=self._readline(2)
            if '@@DLM-READY' in ln: return
        raise RuntimeError('DLM not ready')
    def cmd(self,line,timeout=60):
        line=line.replace('\n',' ').replace('\r',' ')
        self.p.stdin.write(line+'\n'); self.p.stdin.flush()
        end=time.time()+timeout; lines=[]
        while time.time()<end:
            ln=self._readline(2)
            if not ln: continue
            lines.append(ln.rstrip('\n'))
            if ln.startswith('@@CMD ('): return ln,lines
        return None,lines
    def talk(self,prompt):
        line,lines=self.cmd(':gtalk '+prompt)
        if not line: return '(no response)'
        m=re.match(r'@@CMD \(gtalk (.*)\)@@$',line.strip())
        payload=m.group(1) if m else ''
        if payload.startswith('kind=answer|'):
            mm=re.search(r'answer=(.*?)(?:\|matched=|\|source=|$)',payload)
            return mm.group(1) if mm else payload
        if payload.startswith('kind=remember|'): return payload
        return payload or line
    def close(self):
        try: self.p.stdin.close(); self.p.terminate()
        except Exception: pass

def strip_think(txt):
    txt=txt.replace('<|end|>','').replace('<|assistant|>','').strip()
    if len(txt)>260: txt=txt[:260].rsplit('.',1)[0]+'.'
    if '</think>' in txt: txt=txt.split('</think>')[-1].strip()
    if txt.startswith('<think>'): txt=txt.replace('<think>','',1).strip()
    return txt

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--turns',type=int,default=4); ap.add_argument('--max-new',type=int,default=48)
    ap.add_argument('--out',default='out/dlm_superintelligence1_dialogue.txt'); args=ap.parse_args()
    t0=time.time()
    print('loading Superintelligence-1 (CPU, float32)...',flush=True)
    tok=AutoTokenizer.from_pretrained(str(MODEL_DIR),trust_remote_code=True)
    model=AutoModelForCausalLM.from_pretrained(str(MODEL_DIR),trust_remote_code=True,dtype=torch.float32,device_map='cpu')
    model.eval()
    dlm=DLM()
    history=[]; lines=[]
    def llm_reply(messages,max_new=96):
        prompt=tok.apply_chat_template(messages,tokenize=False,add_generation_prompt=True)
        inputs=tok(prompt,return_tensors='pt')
        with torch.no_grad():
            out=model.generate(**inputs,max_new_tokens=max_new,do_sample=False)
        raw=tok.decode(out[0][inputs.input_ids.shape[1]:],skip_special_tokens=False)
        txt=strip_think(raw)
        if not txt: txt=raw.replace('<|end|>','').strip()
        return txt
    # LLM partner opens the conversation
    msgs=[{'role':'system','content':'Reasoning effort: none'},
          {'role':'user','content':'Say hello to DLM.'}]
    llm_msg=llm_reply(msgs,32)
    lines.append(f"Superintelligence-1 (LLM): {llm_msg}")
    history.append({'speaker':'Superintelligence-1','text':llm_msg})
    for turn in range(args.turns):
        dlm_ans=dlm.talk(llm_msg)
        lines.append(f"DLM: {dlm_ans}")
        history.append({'speaker':'DLM','text':dlm_ans})
        if turn==args.turns-1: break
        prompt=f"DLM says: {dlm_ans} Reply in one short sentence."
        msgs=[{'role':'system','content':'Reasoning effort: none'},{'role':'user','content':prompt}]
        llm_msg=llm_reply(msgs,args.max_new)
        lines.append(f"Superintelligence-1 (LLM): {llm_msg}")
        history.append({'speaker':'Superintelligence-1','text':llm_msg})
    dlm.close()
    elapsed=round(time.time()-t0,2)
    lines.append('')
    lines.append(f"[gpu_used_for_this_run=false; model=plasmova/Superintelligence-1 local CPU; turns={args.turns}; elapsed_s={elapsed}]")
    outp=Path(args.out); outp.write_text('\n'.join(lines)+'\n')
    (OUT/'dlm_superintelligence1_dialogue.json').write_text(json.dumps({'metric':'local CPU dialogue','model':'plasmova/Superintelligence-1','model_dir':str(MODEL_DIR),'gpu_used':False,'turns':args.turns,'elapsed_s':elapsed,'history':history},ensure_ascii=False,indent=2))
    print('\n'.join(lines))
if __name__=='__main__': main()
