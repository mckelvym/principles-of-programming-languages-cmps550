; swapper: Symbol x Symbol x SList -> SList
; Usage: (swapper s1 s2 slist) = slist, but with all occurrences of s1 replaced by s2, and all occurrences of s2 replaced by s1.

(define swapper
  (lambda (s1 s2 slist)
    (cond 
      ((null? slist) '())
      (else
       (cons (swapper-sexp s1 s2 (car slist))
             (swapper s1 s2 (cdr slist))
             )
       )
      )
    ))

; swapper-sexp: Symbol x Symbol x SExp -> SExp
; Usage: (swapper-sexp s1 s2 S) = S, but with all occurrences of s1 replaced by s2, and all occurrences of s2 replaced by s1.
(define swapper-sexp
  (lambda (s1 s2 S)
    (cond
      ((symbol? S)
       (cond
         ((eqv? S s1)
          s2)
         ((eqv? S s2)
          s1)
         (else S))
       )
      (else
       (swapper s1 s2 S))
      )          
    ))
