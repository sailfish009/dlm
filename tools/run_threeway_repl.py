#!/usr/bin/env python3
"""Three-way interactive bridge: human + DLM REPL + external Superintelligence-1."""
import argparse, json, os, re, select, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
MARU=Path('/research/maru_v0.0034'); MODEL_DIR=Path('/research/models/Superintelligence-1')
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
sys.path.insert(0,str(MODEL_DIR))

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
        line,_=self.cmd(':gtalk '+prompt)
        if not line: return '(no response)'
        m=re.match(r'@@CMD \(gtalk (.*)\)@@$',line.strip())
        payload=m.group(1) if m else ''
        if payload.startswith('kind=answer|'):
            mm=re.search(r'answer=(.*?)(?:\|matched=|\|source=|$)',payload)
            return mm.group(1) if mm else payload
        if payload.startswith('kind=remember|'): return payload
        return payload or line
    def remember(self,text):
        self.cmd(':pevent '+text)
    def close(self):
        try: self.p.stdin.close(); self.p.terminate()
        except Exception: pass

def strip_think(txt):
    txt=txt.replace('<|end|>','').replace('<|assistant|>','').strip()
    if '</think>' in txt: txt=txt.split('</think>')[-1].strip()
    if txt.startswith('<think>'): txt=txt.replace('<think>','',1).strip()
    if len(txt)>300: txt=txt[:300].rsplit('.',1)[0]+'.'
    return txt

class LLM:
    def __init__(self, enabled=True, max_new=48):
        self.enabled=enabled; self.max_new=max_new
        if not enabled: return
        if not MODEL_DIR.exists():
            raise RuntimeError('Superintelligence-1 not downloaded; run tools/download_superintelligence1.py')
        import torch
        from transformers import AutoModelForCausalLM, AutoTokenizer
        self.torch=torch
        self.tok=AutoTokenizer.from_pretrained(str(MODEL_DIR),trust_remote_code=True)
        self.model=AutoModelForCausalLM.from_pretrained(str(MODEL_DIR),trust_remote_code=True,dtype=torch.float32,device_map='cpu').eval()
    def reply(self,history,human_msg):
        if not self.enabled: return '(llm disabled)'
        convo='\n'.join(f"{h['speaker']}: {h['text']}" for h in history[-8:])
        prompt=('Conversation so far:\n'+convo+
                f'\nHuman: {human_msg}\nReply as Superintelligence-1 in one or two short sentences.')
        msgs=[{'role':'system','content':'Reasoning effort: none'},{'role':'user','content':prompt}]
        pr=self.tok.apply_chat_template(msgs,tokenize=False,add_generation_prompt=True)
        inp=self.tok(pr,return_tensors='pt')
        with self.torch.no_grad():
            out=self.model.generate(**inp,max_new_tokens=self.max_new,do_sample=False)
        txt=self.tok.decode(out[0][inp.input_ids.shape[1]:],skip_special_tokens=False)
        return strip_think(txt) or '(empty)'

def save_transcript(history,outpath,jsonpath):
    lines=[]
    for h in history:
        tag={'human':'human/LLM-user','DLM':'DLM','Superintelligence-1':'Superintelligence-1'}.get(h['speaker'],h['speaker'])
        lines.append(f"{tag}: {h['text']}")
    outpath.write_text('\n'.join(lines)+'\n')
    jsonpath.write_text(json.dumps({'bridge':'dlm_v0.0836 three-way','model':'plasmova/Superintelligence-1','gpu_used':False,'history':history},ensure_ascii=False,indent=2))

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--max-new',type=int,default=48); ap.add_argument('--no-llm',action='store_true')
    ap.add_argument('--out',default=str(ROOT/'out/threeway_dialogue.txt')); ap.add_argument('--json-out',default=str(ROOT/'out/threeway_dialogue.json'))
    ap.add_argument('--turns',type=int,default=0,help='optional max human turns (0 unlimited)')
    args=ap.parse_args()
    llm=LLM(not args.no_llm,args.max_new); dlm=DLM()
    history=[]; t0=time.time(); n=0
    print('=== DLM 3-way REPL: human <-> DLM <-> Superintelligence-1 (CPU) ===')
    print('commands: @dlm msg, @llm msg, @all msg (default), @remember <fact>, quit')
    while True:
        if args.turns and n>=args.turns: break
        try: raw=input('human> ').strip()
        except EOFError: break
        if not raw: continue
        if raw.lower() in ('quit','exit',':quit'): break
        target='all'; msg=raw
        for pfx in ('@dlm','@llm','@all'):
            if raw.lower().startswith(pfx+' '):
                target=pfx[1:]; msg=raw[len(pfx)+1:].strip(); break
        if msg.lower().startswith('@remember '):
            fact=msg[len('@remember '):].strip(); dlm.remember(fact); history.append({'speaker':'human','text':raw});
            print('DLM> remembered:',fact); save_transcript(history,Path(args.out),Path(args.json_out)); n+=1; continue
        history.append({'speaker':'human','text':msg})
        print(f'human> {msg}')
        if target in ('all','dlm'):
            ans=dlm.talk(msg); history.append({'speaker':'DLM','text':ans}); print('DLM>',ans)
        if target in ('all','llm'):
            ans=llm.reply(history,msg); history.append({'speaker':'Superintelligence-1','text':ans}); print('Superintelligence-1>',ans)
        save_transcript(history,Path(args.out),Path(args.json_out)); n+=1
    dlm.close()
    save_transcript(history,Path(args.out),Path(args.json_out))
    print(f'[saved {args.out} | {args.json_out} | turns={n} | elapsed_s={round(time.time()-t0,2)} | gpu_used=false]')
if __name__=='__main__': main()
