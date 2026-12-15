#!/usr/bin/env python3
"""LLM 경계 프록시: Maru는 평문 TCP, 업스트림은 HTTPS.
LLM_URL 미지정 시 /research/models.json 의 qwen-custom 프로바이더를 사용한다."""
import socket, threading, sys, os, json, re, urllib.request
LISTEN=('127.0.0.1',9999)
CFG=os.environ.get("LLM_MODELS_JSON","/research/models.json")
PROVIDER=os.environ.get("LLM_PROVIDER","qwen-custom")
MODEL=os.environ.get("LLM_MODEL")
EFFORT=os.environ.get("LLM_EFFORT")
MOCK=os.environ.get("LLM_MOCK")=="1"
URL=os.environ.get("LLM_URL"); KEY=os.environ.get("LLM_KEY")
def load_cfg():
    global URL, KEY, MODEL
    if MOCK or URL: return
    try:
        d=json.loads(open(CFG).read())["providers"][PROVIDER]
        URL=d["baseUrl"].rstrip("/")+"/chat/completions"
        KEY=d["apiKey"]
        if not MODEL: MODEL=d["models"][0]["id"]
    except Exception as e:
        sys.stderr.write("cfg load failed: %r\n"%e)
def redact(text):
    """Never let a credential reach a log or the wire."""
    if KEY:
        text = text.replace(KEY, "<redacted>")
    return re.sub(r"sk-[A-Za-z0-9_-]{8,}", "<redacted>", text)

def ask(prompt):
    if MOCK or not URL: return ("MOCK:"+prompt).encode()
    payload={"model":MODEL,"messages":[{"role":"user","content":prompt}],
             "max_tokens":4096 if EFFORT else 1024,"temperature":0}
    if EFFORT:
        payload["reasoning_effort"]=EFFORT
        payload["thinking_budget"]={"low":1024,"medium":4096,"high":16384}.get(EFFORT,4096)
    body=json.dumps(payload).encode()
    req=urllib.request.Request(URL,data=body,
        headers={"Content-Type":"application/json","Authorization":"Bearer "+KEY})
    with urllib.request.urlopen(req,timeout=120) as r:
        out=json.loads(r.read())
    return out["choices"][0]["message"].get("content","").encode()
def handle(c):
    try:
        line=b""
        while not line.endswith(b"\n") and len(line)<8192:
            d=c.recv(1)
            if not d: break
            line+=d
        s=line.decode(errors="replace").rstrip("\n")
        prompt=s[4:] if s.startswith("ASK ") else s
        c.sendall(ask(prompt)); c.sendall(b"\x04")
    except Exception as e:
        try: c.sendall(("ERR:"+redact(str(e))).encode()+b"\x04")
        except Exception: pass
    c.close()
load_cfg()
sys.stderr.write("llm proxy model=%r effort=%r url_set=%s\n"%(MODEL, EFFORT, bool(URL))); sys.stderr.flush()
s=socket.socket(); s.setsockopt(socket.SOL_SOCKET,socket.SO_REUSEADDR,1)
s.bind(LISTEN); s.listen(8); s.settimeout(300)
while True:
    try: c,_=s.accept()
    except Exception: break
    threading.Thread(target=handle,args=(c,),daemon=True).start()
