; invert: List -> List
; Usage: (invert lst) = each 2-list element in lst has its elements reversed
(define invert
  (lambda (lst)
    (cond
        ((null? lst)
         '())
        (else (cons 
               (swap-elements (car lst))
               (invert (cdr lst))
               ))
      )
    ))

; swap-elements: List -> List
; Usage: (swap-elements lst) = the position of the first element will be swapped with the second element in the list
(define swap-elements
  (lambda (lst)
    (if (eq? (list-length lst) 2) 
        (list (cadr lst) (car lst))
        (eopl:error 'swap-elements
                    "List must be size 2.~%")
        )        
    ))

; list-length: List -> Int
; Usage: (list-length lst) = the length of lst
(define list-length
  (lambda (lst)
    (if (null? lst)
        0
        (+ 1 (list-length (cdr lst))))
    ))
