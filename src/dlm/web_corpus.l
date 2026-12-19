;;; web_corpus.l — dlm 0.0566: deterministic local web cache fixture for closed-loop search.
;;; Each page: (query url html). Order is search rank (first = deterministic top result).
(define WEB-CORPUS
  (list
    ;; water: 3 pages; top page has one noisy fact; 3 gold facts corroborated across pages.
    (list "water" "https://cache.test/water-1"
          "<p>Water is wet. Water has tension. Water can dissolve salt.</p>")
    (list "water" "https://cache.test/water-2"
          "<p>Water has tension. Water is a liquid.</p>")
    (list "water" "https://cache.test/water-3"
          "<p>Water can dissolve salt. Water is a liquid.</p>")
    ;; france: top page has cold noise; in/have corroborated.
    (list "france" "https://cache.test/france-1"
          "<p>France is cold. France is in Europe.</p>")
    (list "france" "https://cache.test/france-2"
          "<p>France is in Europe. France has Paris.</p>")
    (list "france" "https://cache.test/france-3"
          "<p>France has Paris. France is in Europe.</p>")
    ;; ice: top page has hot noise; cold/can/have corroborated.
    (list "ice" "https://cache.test/ice-1"
          "<p>Ice is hot. Ice is cold.</p>")
    (list "ice" "https://cache.test/ice-2"
          "<p>Ice is cold. Ice can melt. Ice has density.</p>")
    (list "ice" "https://cache.test/ice-3"
          "<p>Ice can melt. Ice has density.</p>")))
