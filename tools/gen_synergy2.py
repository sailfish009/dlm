#!/usr/bin/env python3
"""0501: 초가산성 탐색용 워크로드 B. 표면이 **서로 겹치는** 형태를 노린다.
 b1: 람다 안에 패턴       b2: 람다 안에 절       b3: 패턴 안에 람다
겹침이 있으면 가산성(gap 0)이 깨진다. 깨지지 않으면 가산성이 이 워크로드에서도 성립한다.
"""
from pathlib import Path
R = Path(__file__).resolve().parents[1]
OUT = R / "out/synergy/arms"

# b1: 필터 람다의 몸체가 패턴 매칭
B1B = "(define-function b1 (xs) (l-filter (lambda (x) (and (pair? x) (equal (car x) 'var) (pair? (cdr x)) (symbol? (car (cdr x))) (not (pair? (cdr (cdr x)))))) xs))"
B1A = "(define-function b1 (xs) (l-filter [and (pair? _) (equal (car _) 'var) (pair? (cdr _)) (symbol? (car (cdr _))) (not (pair? (cdr (cdr _))))] xs))"
B1P = "(define-function b1 (xs) (l-filter (lambda (x) (match (var N) x (symbol? N) false)) xs))"
B1AP = "(define-function b1 (xs) (l-filter [match (var N) _ (symbol? N) false] xs))"

# b2: 맵 람다의 몸체가 절 표면
B2B = "(define-function b2 (ps) (l-map (lambda (p) (l-rule (l-atom 'q (list p)) (list (l-atom 'r (list p))))) ps))"
B2A = "(define-function b2 (ps) (l-map [l-rule (l-atom 'q (list _)) (list (l-atom 'r (list _)))] ps))"
B2C = "(define-function b2 (ps) (l-map (lambda (p) (clause (l-atom 'q (list p)) <- (l-atom 'r (list p)))) ps))"
B2AC = "(define-function b2 (ps) (l-map [clause (l-atom 'q (list _)) <- (l-atom 'r (list _))] ps))"

# b3: 패턴이 바인딩한 값을 Arc 람다가 소비
B3B = "(define-function b3 (r) (if (and (pair? r) (equal (car r) 'rule) (pair? (cdr r)) (pair? (cdr (cdr r)))) (l-map (lambda (a) (l-pred a)) (car (cdr (cdr r)))) ()))"
B3A = "(define-function b3 (r) (if (and (pair? r) (equal (car r) 'rule) (pair? (cdr r)) (pair? (cdr (cdr r)))) (l-map [l-pred _] (car (cdr (cdr r)))) ()))"
B3P = "(define-function b3 (r) (match (rule H B) r (l-map (lambda (a) (l-pred a)) B) ()))"
B3AP = "(define-function b3 (r) (match (rule H B) r (l-map [l-pred _] B) ()))"

ARMS = {
    "base": [B1B, B2B, B3B],
    "A":    [B1A, B2A, B3A],
    "P":    [B1P, B2B, B3P],
    "C":    [B1B, B2C, B3B],
    "AP":   [B1AP, B2A, B3AP],
    "AC":   [B1A, B2AC, B3A],
    "ALL":  [B1AP, B2AC, B3AP],
}

TEST = r'''
(define IN1 (list (l-var 'x) '(var x) '(var) '(var x y) 'foo))
(define IN2 (list 'a 'b 'c))
(define IN3 (list (l-rule (l-atom 'p (list "a")) (list (l-atom 'q (list "a")))) '(x y) (l-rule (l-atom 'r ()) ())))
(emit "R-B1" (b1 IN1))
(emit "R-B2" (b2 IN2))
(emit "R-B3" (b3 (car IN3)))
(emit "R-B3B" (b3 (l-nth IN3 2)))
'''
(OUT).mkdir(parents=True, exist_ok=True)
for tag, forms in ARMS.items():
    (OUT / f"b_{tag}.l").write_text("\n".join(forms) + "\n" + TEST)
    (OUT / f"b_{tag}.txt").write_text("\n".join(forms))
print("workload B arms:", len(ARMS))
