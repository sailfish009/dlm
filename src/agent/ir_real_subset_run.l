(load "data/ir/maru_real_subset.l")
(set MARU-IR-EXTERNALS MARU-REAL-EXTERNALS)
(set MARU-IR-SUBSET MARU-REAL-SUBSET)
(emit "REAL-SUBSET" (ir-build-cmd))
