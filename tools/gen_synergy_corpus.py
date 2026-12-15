#!/usr/bin/env python3
"""0500: 3축(Arc / Shen패턴 / Shen절) 조합 행렬용 7-arm 코퍼스 생성.

워크로드 = 4개 함수(정규화 모듈의 최소형). 각 함수는 축별 변형을 가진다.
 arm  = (표준) (Arc) (Shen패턴) (Shen절) (Arc+패턴) (Arc+절) (셋 다)
의미는 전부 같아야 하며, arm 파일이 스스로 결과를 출력해 대조한다.
"""
from pathlib import Path
R = Path(__file__).resolve().parents[1]
OUT = R / "out/synergy"

# ---- 함수별 변형 ----
# f1: (var N) 판정 — 패턴만 적용된다
B1 = "(define-function s-var? (x) (and (pair? x) (equal (car x) 'var) (pair? (cdr x)) (symbol? (car (cdr x))) (not (pair? (cdr (cdr x))))))"
P1 = "(define-function s-var? (x) (match (var N) x (symbol? N) false))"

# f2: (atom P Args) 판정 — 패턴과 Arc 람다가 둘 다 적용된다
B2 = ("(define-function s-atom? (a) (and (pair? a) (equal (car a) 'atom) (pair? (cdr a)) "
      "(symbol? (car (cdr a))) (l-list? (car (cdr (cdr a)))) (not (pair? (cdr (cdr (cdr a))))) "
      "(not (l-any? (lambda (x) (not (l-term? x))) (car (cdr (cdr a)))))))")
A2 = ("(define-function s-atom? (a) (and (pair? a) (equal (car a) 'atom) (pair? (cdr a)) "
      "(symbol? (car (cdr a))) (l-list? (car (cdr (cdr a)))) (not (pair? (cdr (cdr (cdr a))))) "
      "(not (l-any? [(not (l-term? _))] (car (cdr (cdr a)))))))")
P2 = ("(define-function s-atom? (a) (match (atom P Args) a "
      "(and (symbol? P) (l-list? Args) (not (l-any? (lambda (x) (not (l-term? x))) Args))) false))")
AP2 = ("(define-function s-atom? (a) (match (atom P Args) a "
       "(and (symbol? P) (l-list? Args) (not (l-any? [(not (l-term? _))] Args))) false))")

# f3: 규칙 구성 — 절 표면만 적용된다
B3 = "(define-function s-rule () (l-rule (l-atom 'p (list 'X 'Y)) (list (l-atom 'q (list 'X 'Y)))))"
C3 = "(define-function s-rule () (clause (l-atom 'p (list 'X 'Y)) <- (l-atom 'q (list 'X 'Y))))"

# f4: 항 필터 — Arc 람다만 적용된다
B4 = "(define-function s-terms (xs) (l-filter (lambda (x) (l-term? x)) xs))"
A4 = "(define-function s-terms (xs) (l-filter [l-term? _] xs))"

ARMS = {
    "base": [B1, B2, B3, B4],
    "A":    [B1, A2, B3, A4],
    "P":    [P1, P2, B3, B4],
    "C":    [B1, B2, C3, B4],
    "AP":   [P1, AP2, B3, A4],
    "AC":   [B1, A2, C3, A4],
    "ALL":  [P1, AP2, C3, A4],
}

TEST = r'''
(define IN1 (list (l-var 'x) '(var x) '(var) '(var x y) 'foo))
(define IN2 (list (l-atom 'p (list "a" (l-var 'x))) '(atom 3 ()) (l-atom 'p '(1)) '(atom p ((var v))) '(atom p ("a"))))
(define IN3 (list (l-var 'v) "a" (l-atom 'p ()) '(foo bar)))
(emit "R-VAR" (l-map [s-var? _] IN1))
(emit "R-ATOM" (l-map [s-atom? _] IN2))
(emit "R-RULE" (s-rule))
(emit "R-TERMS" (s-terms IN3))
'''

(OUT / "arms").mkdir(parents=True, exist_ok=True)
for tag, forms in ARMS.items():
    body = "\n".join(forms) + "\n" + TEST
    (OUT / "arms" / f"{tag}.l").write_text(body)
    names = ["".join(["s-", n]) for n in ["var?", "atom?", "rule", "terms"]]
    (OUT / "arms" / f"{tag}.txt").write_text("\n".join(forms))
print("generated", len(ARMS), "arms in", OUT / "arms")
