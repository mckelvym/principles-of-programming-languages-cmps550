; List ::= ()
;      ::= ( Scheme-Value . List )

; list-length: List -> Int
; Usage: (list-length 1) = the length of 1

(define list-length
  (lambda (lst)
    (if (null? lst)
        0
        (+ 1 (list-length (cdr lst))))
    ))