#!/usr/bin/env python3
"""원본 서식을 보존하며 (lambda (x) BODY) -> [BODY[x:=_]] 만 치환한다.
안전 규칙: BODY 안에 내부 바인더(lambda/let/let*/define-function)가 있으면 건너뛴다(0470 실패 방지).
문자열/주석은 스캔에서 제외한다. 파싱 불가면 아무것도 쓰지 않는다."""
import re, sys
from pathlib import Path

BINDER_RE = re.compile(r'\((lambda|let\*?|define-function|define-form|fn|with)\b')

def scan_span(text, start):
    """text[start]=='(' 에서 시작하는 폼의 끝 인덱스(포함)"""
    d = 0; i = start; instr = False; esc = False
    while i < len(text):
        ch = text[i]
        if instr:
            if esc: esc = False
            elif ch == '\\': esc = True
            elif ch == '"': instr = False
        elif ch == ';':
            j = text.find('\n', i); i = len(text) if j < 0 else j; continue
        elif ch == '"': instr = True
        elif ch == '(': d += 1
        elif ch == ')':
            d -= 1
            if d == 0: return i
        i += 1
    raise ValueError('unbalanced')

def find_lambdas(text):
    """(lambda (x) BODY) 위치 목록: (start, end, var, body_start, body_end)"""
    out = []; i = 0; instr = False; esc = False
    while i < len(text):
        ch = text[i]
        if instr:
            if esc: esc = False
            elif ch == '\\': esc = True
            elif ch == '"': instr = False
            i += 1; continue
        if ch == ';':
            j = text.find('\n', i); i = len(text) if j < 0 else j; continue
        if ch == '"': instr = True; i += 1; continue
        if text.startswith('(lambda', i) and (i + 7 >= len(text) or text[i+7] in ' \n\t()'):
            m = re.match(r'\(lambda\s+\((\w+)\)\s', text[i:])
            if m:
                var = m.group(1); body_start = i + m.end()
                end = scan_span(text, i)
                out.append((i, end, var, body_start, end))
                i = end + 1; continue
        i += 1
    return out

def convert_text(text):
    lams = find_lambdas(text)
    reps = []; converted = 0; skipped = 0
    for (a, b, var, bs, be) in lams:
        body = text[bs:be]
        if BINDER_RE.search(body): skipped += 1; continue
        if '[' in body or ']' in body: skipped += 1; continue
        nb = re.sub(r'(?<![\w-])' + re.escape(var) + r'(?![\w-])', '_', body)
        reps.append((a, b + 1, '[' + nb + ']')); converted += 1
    if not reps: return text, 0, skipped
    out = []; last = 0
    for a, b, rep in reps:
        out.append(text[last:a]); out.append(rep); last = b
    out.append(text[last:])
    return ''.join(out), converted, skipped

if __name__ == '__main__':
    tot_b = tot_a = tot_c = tot_s = 0
    for path in sys.argv[1:]:
        p = Path(path); before = p.read_text()
        after, c, s = convert_text(before)
        p.write_text(after)
        tot_b += len(before); tot_a += len(after); tot_c += c; tot_s += s
        print(f"{path}: {len(before)} -> {len(after)} ({len(after)-len(before):+d}) converted={c} skipped={s}")
    print(f"TOTAL {tot_b} -> {tot_a} ({(tot_a-tot_b)/max(1,tot_b)*100:+.2f}%) converted={tot_c} skipped={tot_s}")
