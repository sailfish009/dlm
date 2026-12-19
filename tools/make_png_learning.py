#!/usr/bin/env python3
"""Render a real DLM REPL learning dialogue (web search + deductive language
rules) from ./repl.sh (external Maru v0.0006) into a PNG + text transcript."""
import os, pty, select, time, re, signal, subprocess
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT  = os.path.join(ROOT, "docs", "demo", "dlm_repl_learning.png")
RAW  = os.path.join(ROOT, "docs", "demo", "dlm_learning_session_raw.txt")
PRET = os.path.join(ROOT, "docs", "demo", "dlm_learning_session.txt")
ANSI = re.compile(rb"\x1b\[[0-9;]*[A-Za-z]|\x1b\][^\x07]*\x07")

SCRIPT = [
    ":websearch water",
    ":webask water",
    ":dlmode 1",
    ":dlpos depend alice bob alice depends in bob",
    ":dlneg alice depends in bob",
    ":dlpos depend alice bob alice really depends on bob",
    ":dlpos depend carol dave carol depends on dave",
    ":dlpos madeof book paper book is made of paper",
    ":dlpos madeof table wood table is made from wood",
    ":dlneg erin depends in frank",
    ":dlneg chair is made with metal",
    ":dlparse erin depends on frank",
    ":dlparse erin really depends on frank",
    ":dlsay depend erin frank",
    ":dlparse chair is made of metal",
    ":dlparse chair is made from metal",
    ":dlsay madeof chair metal",
    ":dlstatus",
]


def run_session():
    pid, fd = pty.fork()
    if pid == 0:
        os.chdir(ROOT)
        os.execv("/bin/bash", ["bash", os.path.join(ROOT, "repl.sh")])
    events = []
    t0 = time.time()

    def pump(deadline):
        while time.time() < deadline:
            r, _, _ = select.select([fd], [], [], 0.05)
            if r:
                try:
                    d = os.read(fd, 4096)
                except OSError:
                    return
                if not d:
                    return
                events.append((time.time() - t0, d))
            else:
                time.sleep(0.01)

    pump(t0 + 1.8)
    for line in SCRIPT:
        for ch in line + "\n":
            os.write(fd, ch.encode())
            time.sleep(0.005)
        pump(time.time() + 0.45)
    try:
        os.write(fd, b"\x04")
    except OSError:
        pass
    pump(time.time() + 0.4)
    try:
        os.kill(pid, signal.SIGKILL)
    except Exception:
        pass
    try:
        os.waitpid(pid, 0)
    except Exception:
        pass
    return b"".join(c for _, c in events)


def pretty_pattern(s):
    import re as _re
    s = _re.sub(r"pyopt;s([^;]*);;", lambda m: " OPT(" + m.group(1) + ") ", s)
    s = _re.sub(r"pyalt;s([^;]*);s([^;]*);;", lambda m: " ALT(" + m.group(1) + "|" + m.group(2) + ") ", s)
    s = _re.sub(r"a(\d+);", r" [\1] ", s)
    s = _re.sub(r"s([^;]*);", r" \1 ", s)
    return " ".join(s.replace(";", " ").split())


def clean_atom(s):
    m = re.match(r"\(atom (\S+) \((.*)\)\)$", s)
    if m:
        return m.group(1) + "(" + m.group(2).replace(" ", ", ") + ")"
    return s


def prettify(raw):
    lines = [l.strip() for l in raw.split("\n")]
    out = []
    for line in lines:
        if not line:
            continue
        # echo of an input command
        if line in SCRIPT:
            out.append(line)
            continue
        mb = re.match(r"@@CMD (?!\()(.*)@@$", line)
        if mb:
            out.append("  -> answer: " + mb.group(1))
            continue
        m = re.match(r"@@CMD \((.*)\)@@$", line)
        if m:
            body = m.group(1)
            if body.startswith("websearch "):
                mm = re.search(r"mode (\S+) query (\S+) pages (\d+) expansions (\d+) candidates (\d+) admitted (\d+) rejected (\d+) answer (.*?) roundtrip (\S+)$", body)
                if mm:
                    mode, q, pages, exp, cand, adm, rej, ans, rt = mm.groups()
                    out.append(f"  -> web search [{mode}] q={q}: {pages} pages, {exp} branches -> {cand} candidates, {adm} admitted ({rej} rejected)")
                    out.append(f"     answer: {ans}  (roundtrip {rt})")
                else:
                    out.append("  -> " + body)
            elif body.startswith("dlmode "):
                out.append(f"  -> language mode {body.split()[1]} (deductive generalization + negative constraints)")
            elif body.startswith("dlpos "):
                if "learned" in body:
                    mm = re.search(r"pattern (.*)$", body)
                    out.append(f"  -> learned surface rule: {pretty_pattern(mm.group(1)) if mm else ''}")
                else:
                    out.append("  -> " + body)
            elif body.startswith("dlparse "):
                parts = body.split(" ", 2)
                if parts[1] == "learned":
                    out.append("  -> understood (learned): " + clean_atom(parts[2]))
                elif parts[1] == "mechanical":
                    out.append("  -> mechanical fallback: " + clean_atom(parts[2]))
                else:
                    out.append("  -> abstained (no learned rule matched)")
            elif body.startswith("dlsay "):
                out.append("  -> generated: " + body[len("dlsay "):])
            elif body.startswith("dlneg "):
                pass
            elif body.startswith("dlstatus rules"):
                mm = re.match(r"dlstatus rules (\d+) pos (\d+) neg (\d+) rev (\d+) mode (\d+)", body)
                if mm:
                    out.append(f"  -> status: rules {mm.group(1)}, positives {mm.group(2)}, negatives {mm.group(3)}, revisions {mm.group(4)}, mode {mm.group(5)}")
                else:
                    out.append("  -> " + body)
            else:
                out.append("  -> " + body)
            continue
        m = re.match(r"@@LANGDL-RETRACT (\d+)@@$", line)
        if m:
            out.append("  -> RETRACT: counterexample matched learned rule " + m.group(1))
            continue
        m = re.match(r"@@LANGDL-NEG \((.*)\)@@$", line)
        if m:
            out.append("  -> negative constraint applied: " + m.group(1))
            continue
        if line.startswith("@@"):
            continue
        if line.strip().startswith("dlm>"):
            continue
        out.append(line)
    return "\n".join(out)


def wrap(line, width):
    if len(line) <= width:
        return [line]
    out = []
    cur = line
    first = True
    while len(cur) > width:
        cut = width
        if not first:
            cut = width - 4
        out.append(cur[:cut])
        cur = "    " + cur[cut:].lstrip()
        first = False
    out.append(cur)
    return out


def render(text):
    font = ImageFont.truetype("/usr/share/fonts/noto/NotoSansMono-Light.ttf", 15)
    cols = 106
    lh = 21
    lines = []
    for ln in text.split("\n"):
        if ln.strip():
            lines.extend(wrap(ln, cols))
    W = 1000
    H = lh * len(lines) + 58
    img = Image.new("RGB", (W, H), (22, 24, 28))
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, W, 30], fill=(36, 40, 48))
    d.text((12, 7), "dlm repl · learning dialogue · Maru v0.0006 + DLM v0.0568",
           font=font, fill=(160, 170, 185))
    y = 38
    for ln in lines:
        c = (232, 234, 238)
        if ln.startswith(":"):
            c = (120, 190, 255)
        elif "RETRACT" in ln or "counterexample" in ln:
            c = (255, 150, 110)
        elif "learned" in ln or "understood" in ln or "generated:" in ln:
            c = (130, 225, 170)
        elif "abstained" in ln:
            c = (230, 160, 160)
        elif ln.startswith("  "):
            c = (155, 178, 215)
        d.text((12, y), ln, font=font, fill=c)
        y += lh
    return img


def main():
    raw = run_session()
    txt = ANSI.sub(b"", raw).decode("utf-8", "replace").replace("\r\n", "\n").replace("\r", "")
    open(RAW, "w").write(txt)
    pretty = prettify(txt)
    open(PRET, "w").write(pretty + "\n")
    render(pretty).save(OUT, "PNG", optimize=True)
    print(pretty)
    print("PNG:", OUT, os.path.getsize(OUT), "bytes")


if __name__ == "__main__":
    main()
