(load "data/ir/maru_top_ops.l")
(set MARU-IR-SUBSET MARU-IR-TOP-OPS)
(emit "TOP-OPS" (ir-build-cmd))
