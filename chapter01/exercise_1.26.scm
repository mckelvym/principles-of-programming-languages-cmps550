; up: List -> List
; Usage: (up lst) = lst, but with each top-level element of lst having its parenthesis removed or if the element is not a list, it is included as is.

(define up
  (lambda (lst)
    (cond
      ((null? lst) '())
      ((list? (car lst))
       (append (car lst)
               (up (cdr lst)))
       )
      ((symbol? (car lst))
       (append (list (car lst)) (up (cdr lst)))
       )
      )
    ))