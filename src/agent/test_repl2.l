;;; 0503: REPL 명령 확장 (:observe/:round/:warrant/:stale) + 화자 표시
(emit "R2-OBS" (meta-line (ds-tokens ":observe a b")))
(emit "R2-OBS2" (meta-line (ds-tokens ":observe b c")))
(emit "R2-STALE" (meta-line (ds-tokens ":stale")))
(emit "R2-WARRANT" (meta-line (ds-tokens ":warrant")))
(emit "R2-HELP" (meta-line (ds-tokens ":help")))
;;; 화자: 사람 문장 r1 -> fromModel 0, 모델 문장 m2 -> fromModel 1
(emit "R2-H" (dlm 'read "alice can read report"))
(set *speaker* "model")
(emit "R2-M" (dlm 'read "bob can read summary"))
(set *speaker* "human")
(define ST (meta-line (ds-tokens ":status")))
(emit "R2-FROMMODEL" (l-nth ST 14))
(emit "R2-TURNS" (l-map (lambda (p) (car p)) pv-sentences))
