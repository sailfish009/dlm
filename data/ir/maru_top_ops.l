;;; maru_top_ops.l — dlm 0.0578 top-frequency opcode family proof fixture.
(define MARU-IR-TOP-OPS
  (list
    (list 'fn "topops" "ptr"
      (list (list "ptr" "%p"))
      (list
        (list 'block "entry"
          (list
            (list 'alloca "%t" "ptr")
            (list 'bitcast "%b" "ptr" "ptr" "%p")
            (list 'inttoptr "%i" "%word" "ptr" 0)
            (list 'ptrtoint "%w" "ptr" "i64" "%b")
            (list 'store "ptr" "%b" "%p")
            (list 'load "%l" "ptr" "%b")
            (list 'ret "ptr" "%l"))))
      "topops-fixture")))
