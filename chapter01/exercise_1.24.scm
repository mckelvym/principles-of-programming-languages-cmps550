; every: Predicate x List -> Boolean
; Usage: (every? pred list) = #f if any element in lst fails to satisfy pred, #t otherwise

(define every?
  (lambda (pred lst)
    (if (null? lst)
       #t
      (and (pred (car lst))
           (every? pred (cdr lst)))
      )
    ))

