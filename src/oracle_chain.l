;; oracle_chain.l — 0443: Maru가 fd(basis,CLEAN)를 1024입력 전수로 독립 재계산해 C 방출과 대조.
(define TH-B0 (th-err TH-BASIS-B0 TH-ALL 0))
(define TH-B3 (th-err TH-BASIS-B3 TH-ALL 0))
(print "TH-MARU b0=" TH-B0 " b3=" TH-B3 " n=" (l-len TH-ALL) "\n")
(print "OR-PARITY " (if (and (= TH-B0 TH-FD-B0) (= TH-B3 TH-FD-B3) (= (l-len TH-ALL) 1024)) "PASS" "FAIL") "\n")
