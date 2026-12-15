#!/usr/bin/env python3
"""0473 P3: diff 가 (lambda (x) BODY -> [BODY'] 형태인지 검사한다."""
import difflib, sys, re
a = open(sys.argv[1], encoding='utf-8').read().splitlines()
b = open(sys.argv[2], encoding='utf-8').read().splitlines()
bad = 0; changed = 0
for line in difflib.unified_diff(a, b, lineterm='', n=0):
    if line.startswith(('---', '+++', '@@')): continue
    if line.startswith('-'):
        changed += 1
        body = line[1:]
        if '(lambda (' not in body and '(lambda(' not in body:
            print("VIOLATION(-):", body[:90]); bad += 1
    elif line.startswith('+'):
        body = line[1:]
        if '[' not in body:
            print("VIOLATION(+):", body[:90]); bad += 1
print(f"changed_lines={changed} violations={bad}")
sys.exit(0 if bad == 0 else 1)
