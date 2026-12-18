;;; 0515: 관측배분을 대화로 — :query 가 폐포 차이 원자를 묻고 :yes 가 후보를 좁힌다
(emit "DL-O1" (meta-line (ds-tokens ":observe a b")))
(emit "DL-O2" (meta-line (ds-tokens ":observe b c")))
(emit "DL-O3" (meta-line (ds-tokens ":observe c d")))
(emit "DL-Q1" (meta-line (ds-tokens ":query")))
(emit "DL-Y1" (meta-line (ds-tokens ":yes")))
(emit "DL-Q2" (meta-line (ds-tokens ":query")))
(emit "DL-CAND" (meta-line (ds-tokens ":cand")))
