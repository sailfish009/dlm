#!/usr/bin/env python3
"""0477: 모델과 영문으로 대화한 장면을 **PNG 한 장**으로 렌더한다(GIF 제거).
세션은 실제 ./repl.sh + 로컬 LLM 프록시. @@...@@ 는 표시 계층에서만 읽기 쉬운 줄로 바꾼다."""
import os, pty, select, time, re, signal, subprocess
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT  = os.path.join(ROOT, "docs", "demo", "dlm_llm_repl.png")
RAW  = os.path.join(ROOT, "docs", "demo", "llm_session_raw.txt")
PRET = os.path.join(ROOT, "docs", "demo", "llm_session.txt")
ANSI = re.compile(rb"\x1b\[[0-9;]*[A-Za-z]|\x1b\][^\x07]*\x07")
MODEL = os.environ.get("LLM_MODEL") or "deepseek-v4.1-flash-1214"

SCRIPT = [
    ("alice can read report", 2.5),
    (":ask In one short English sentence, state that alice may read the report.", 15.0),
    (":ask Reply with exactly one line, all lowercase, no final period, using only these tokens: bob can read summary", 15.0),
    (":observe a b", 2.0),
    (":observe b c", 2.0),
    (":observe c d", 2.0),
    (":query", 2.5),
    (":yes", 2.0),
    (":query", 2.0),
    (":round", 25.0),
    (":warrant", 2.0),
    ("no one can write report", 2.5),
    ("alice can write report", 2.5),
    (":retract b c", 2.0),
    (":stale", 2.0),
    (":status", 2.5),
]

def run_session():
    pid, fd = pty.fork()
    if pid == 0:
        os.chdir(ROOT)
        os.execv("/bin/bash", ["bash", os.path.join(ROOT, "repl.sh")])
    events=[]; t0=time.time()
    def pump(deadline):
        while time.time() < deadline:
            r,_,_ = select.select([fd],[],[],0.05)
            if r:
                try: d=os.read(fd,4096)
                except OSError: return False
                if not d: return False
                events.append((time.time()-t0, d))
            else:
                time.sleep(0.01)
        return True
    pump(t0+2.0)
    for line, wait in SCRIPT:
        for ch in line + "\n":
            os.write(fd, ch.encode()); time.sleep(0.010)
        pump(time.time()+wait)
    try: os.write(fd, b"\x04")
    except OSError: pass
    pump(time.time()+0.6)
    try: os.kill(pid, signal.SIGKILL)
    except Exception: pass
    try: os.waitpid(pid,0)
    except Exception: pass
    return b"".join(c for _,c in events)

def pat(a):
    m=re.match(r"\(atom (\S+) \((.*)\)\)$", a)
    if m: return m.group(1)+"("+m.group(2)+")"
    return a

def prettify(raw):
    out=[]
    for line in raw.split("\n"):
        m=re.match(r"@@READ (\S+) \((ingested|abstain|reject|revised)\s*(.*)\)@@", line.strip())
        if m:
            turn, verdict, rest = m.groups()
            if verdict=="ingested":
                bits=[]
                for key in ("facts","rules","prohibitions","guards","atoms"):
                    m2=re.search(key+r" (\d+)", rest)
                    if m2 and m2.group(1)!="0": bits.append(f"{key} {m2.group(1)}")
                out.append("  -> ingested  (" + ", ".join(bits) + ")")
            elif verdict=="abstain":
                out.append("  -> abstained (not in the vocabulary)")
            elif verdict=="reject":
                out.append(f"  -> REJECTED  {rest.strip()}")
            else:
                out.append(f"  -> {verdict} {rest.strip()}")
            continue
        m=re.match(r"@@ASK-REPLY (.*)@@", line.strip())
        if m: out.append(f"  model: {m.group(1)}"); continue
        m=re.match(r"@@ROUND-PARSE \((.*)\)@@", line.strip())
        if m: out.append("  model proposes a rule: grandparent:parent,parent" if "ok" in m.group(1) else f"  model reply parsed: {m.group(1)}"); continue
        m=re.match(r"@@ROUND-VERDICT \((.*)\)@@", line.strip())
        if m:
            v=m.group(1)
            if v.startswith("accept"): out.append(f"  -> ADMITTED by kernel  ({v})")
            elif v.startswith("reject"): out.append(f"  -> REJECTED by kernel  ({v})")
            else: out.append(f"  -> {v}")
            continue
        m=re.match(r"@@CMD \((.*)\)@@", line.strip())
        if m:
            body=m.group(1)
            if body.startswith("query"):
                mq=re.match(r"query ask (\(.*\)|\(atom .*\)|\S+) cands (\d+)", body)
                if mq: out.append("  ? is "+pat(mq.group(1))+" true?   ("+mq.group(2)+" candidates)")
                else: out.append("  " + body)
            elif body.startswith("answer"):
                ma=re.match(r"answer (yes|no) (\(.*\)|\(atom .*\)|\S+) cands (\d+)", body)
                if ma:
                    inner=ma.group(2)
                    mi=re.match(r"\(atom (\S+) \((.*)\)\)$", inner)
                    out.append("  human: "+ma.group(1).upper()+"  "+("(rejected)" if ma.group(1)=="no" else "")+"  candidates left: "+ma.group(3))
                else: out.append("  " + body)
            elif body.startswith("stale"):
                out.append("  stale: " + ("none" if "stale ()" in body else "1 rule lost evidence (fact)"))
            elif body.startswith("warrant"):
                mm=re.search(r"warrant (\d+)", body)
                n=mm.group(1) if mm else "?"
                tier="base" if " base " in body else ("chained" if " chained " in body else "")
                out.append(f"  warrant: {n} rule(s) recorded · tier {tier}".rstrip())
            elif body.startswith("status") or body.startswith("ok facts"):
                out.append("  " + body)
            continue
        if line.strip()=="" or line.strip().startswith("@@"): continue
        out.append(line.rstrip())
    return "\n".join(out)

def render(text, model):
    font=ImageFont.truetype("/usr/share/fonts/noto/NotoSansMono-Light.ttf", 15)
    cw=font.getlength("M"); lh=20; cols=84
    lines=[l for l in text.split("\n") if l.strip()]
    rows=len(lines)
    W=int(cw*cols+30); H=int(lh*rows+58)
    img=Image.new("RGB",(W,H),(22,24,28)); d=ImageDraw.Draw(img)
    d.rectangle([0,0,W,28], fill=(36,40,48))
    d.text((12,7), f"dlm repl · maru + {model} · English only", font=font, fill=(150,158,170))
    y=36
    for ln in lines:
        if len(ln) > cols: ln = ln[:cols-3] + "..."
        c=(232,234,238)
        if ln.startswith(":"): c=(120,190,255)
        elif ln.startswith("  model:"): c=(240,200,120)
        elif "ingested" in ln: c=(120,220,160)
        elif "abstained" in ln: c=(230,150,150)
        elif "REJECTED" in ln: c=(255,120,120)
        elif "ADMITTED" in ln: c=(140,225,170)
        elif ln.startswith("  "): c=(150,170,210)
        d.text((12,y), ln, font=font, fill=c); y+=lh
    return img

def main():
    proxy=subprocess.Popen(["python3", os.path.join(ROOT,"tools","llm_proxy.py")],
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    time.sleep(1.0)
    try:
        raw = run_session()
    finally:
        proxy.terminate()
    text = prettify(ANSI.sub(b"", raw).decode("utf-8","replace").replace("\r\n","\n").replace("\r",""))
    open(RAW,"w").write(raw.decode("utf-8","replace"))
    open(PRET,"w").write(text+"\n")
    render(text, MODEL).save(OUT, "PNG", optimize=True)
    print(text)
    print("PNG:", OUT, os.path.getsize(OUT), "bytes")

if __name__ == "__main__":
    main()
