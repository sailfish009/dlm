;;; 0504: fgrammar 선언적 문법 라이브러리 복귀 — 선언 -> 인식기
(define DECL '((S => ((x x)) (sem root (0)) N)))
(emit "FG-ACC" (fg-accept-alts (list "cat") DECL))
(emit "FG-NO" (fg-accept-alts (list "the") DECL))
(emit "FG-DEF" (if (defined? 'fg-gen-list) 'yes 'no))
