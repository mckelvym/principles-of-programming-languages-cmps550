; flatten: List -> List
; Usage: (flatten lst) = lst, but with all of the inner parentheses removed from the elements in the list

(define flatten
  (lambda (lst)
    (cond
      ((null? lst) '())
      ((list? (car lst))
       (append (flatten (car lst))
               (flatten (cdr lst)))
       )
      ((symbol? (car lst))
       (append (list (car lst)) (flatten (cdr lst)))
       )
      )
    ))

