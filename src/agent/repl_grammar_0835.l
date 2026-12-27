;; interactive grammar-profile DLM REPL with initialized verified data
(ar-load-numwords "data/maru_number_words.tsv")
(ar-load "data/verified_axioms.tsv")
(wb-load 10)
(ud-reset)
(emit "DLM-READY" "grammar-v0835")
(emit "DLM-OUT" (dlm-repl))
