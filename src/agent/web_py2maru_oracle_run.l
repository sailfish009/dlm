;;; Independent fresh-Maru execution oracle for DLM-generated Maru Lisp files.
;;; Generated file is passed before this script in argv; top-level generated
;;; code (e.g. FizzBuzz) executes while loading. Function files are called here.
(if (defined? 'is_even)
    (emit "WPM-RESULT" (list 'is_even (is_even 4) (is_even 5))))
(if (defined? 'triple)
    (emit "WPM-RESULT" (list 'triple (triple 5) (triple 0))))
(if (defined? 'fact)
    (emit "WPM-RESULT" (list 'fact (fact 5))))
(emit "WPM-ORACLE-DONE" 'true)
