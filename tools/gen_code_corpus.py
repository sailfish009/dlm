#!/usr/bin/env python3
"""0475: 모델이 생성할 법한 코드 24쌍(표준형/compact형) 생성."""
import json
from pathlib import Path
R = Path(__file__).resolve().parents[1]
pairs = []
def add(name, std, cmp): pairs.append((name, std, cmp))

# 1-6: 람다
for i, (op, k) in enumerate([("+", 1), ("*", 2), ("-", 3), ("+", 10), ("*", 7), ("-", 5)]):
    add(f"lam{i}", f"(lambda (x) ({op} x {k}))", f"[{op} _ {k}]")
# 7-10: let + 람다
add("let0", "(let ((f (lambda (x) (* x 2)))) (f 21))", "(let ((f [* _ 2])) (f 21))")
add("let1", "(let ((g (lambda (x) (+ x 1)))) (g 41))", "(with ((g [+ _ 1])) (g 41))")
add("let2", "(let ((a 3) (b 4)) (+ a b))", "(with ((a 3) (b 4)) (+ a b))")
add("let3", "(let ((xs (list 1 2 3))) (map (lambda (x) (* x x)) xs))", "(let ((xs (list 1 2 3))) (map [* _ _] xs))")
# 11-14: 규칙 후보(DLM l-rule)
add("rule0", "(l-rule (l-atom 'ancestor (list (l-var 'x) (l-var 'y))) (list (l-atom 'parent (list (l-var 'x) (l-var 'y)))))",
            "(clause (l-atom 'ancestor (list (l-var 'x) (l-var 'y))) <- (l-atom 'parent (list (l-var 'x) (l-var 'y))))")
add("rule1", "(l-rule (l-atom 'parent (list (l-var 'x) (l-var 'y))) (list (l-atom 'child (list (l-var 'y) (l-var 'x)))))",
            "(clause (l-atom 'parent (list (l-var 'x) (l-var 'y))) <- (l-atom 'child (list (l-var 'y) (l-var 'x))))")
# 15-18: 필터/결합자
add("filter0", "(l-filter (lambda (p) (not (equal (car p) 'a))) ps)", "(l-filter [not (equal (car _) 'a)] ps)")
add("filter1", "(l-filter (lambda (x) (equal x 2)) xs)", "(l-filter [equal _ 2] xs)")
add("keep0", "(if (not (pair? xs)) () (if (> (car xs) 1) (cons (car xs) (arc-keep (lambda (x) (> x 1)) (cdr xs))) (arc-keep (lambda (x) (> x 1)) (cdr xs))))",
             "(arc-keep [> _ 1] xs)")
add("some0", "(arc-some (lambda (x) (equal x 3)) xs)", "(arc-some [equal _ 3] xs)")
# 19-22: fn/def
add("fn0", "(lambda (a b) (+ a b))", "(fn (a b) (+ a b))")
add("def0", "(define-function sq (x) (* x x))", "(def (sq x) (* x x))")
add("aif0", "(let ((it (+ 1 2))) (if it (* it 10) 0))", "(aif (+ 1 2) (* it 10) 0)")
add("awhen0", "(let ((it (car (list 5)))) (if it (+ it 1) ()))", "(awhen (car (list 5)) (+ it 1))")
# 23-24: 중첩
add("nest0", "(lambda (x) (not (l-term? x)))", "[not (l-term? _)]")
add("nest1", "(map (lambda (x) (list x x)) (list 1 2))", "(map (fn (x) (list x x)) (list 1 2))")

(R/"out").mkdir(exist_ok=True)
with open(R/"out/code_pairs.tsv", "w", encoding="utf-8") as f:
    for n, s, c in pairs:
        f.write(f"{n}\t{s}\t{c}\n")
# 평가 스크립트: 표준형과 compact형을 각각 emit (같은 값이어야 함)
APPLY = {n: args for n, args in [("lam%d" % i, "5") for i in range(6)] + [("fn0", "3 4"), ("nest0", "1")]}
lines = []
for n, s, c in pairs:
    if n in APPLY:
        env = "(let ((ps ()) (xs (list 1 2 3))) "
        lines.append(f'(emit "STD {n}" {env}({s} {APPLY[n]})))')
        lines.append(f'(emit "CMP {n}" {env}({c} {APPLY[n]})))')
    elif s.startswith("(define-function"):
        lines.append(f'(begin {s} (emit "STD {n}" (sq 7)))')
        lines.append(f'(begin {c} (emit "CMP {n}" (sq 7)))')
    else:
        env = "(let ((ps (list (list 'a 1) (list 'b 2))) (xs (list 1 2 3))) "
        lines.append(f'(emit "STD {n}" {env}{s}))')
        lines.append(f'(emit "CMP {n}" {env}{c}))')
(R/"out/code_eval.l").write_text("\n".join(lines) + "\n", encoding="utf-8")
print(f"{len(pairs)} pairs -> out/code_pairs.tsv, out/code_eval.l")
