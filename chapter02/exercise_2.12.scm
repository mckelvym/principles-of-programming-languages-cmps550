;(empty-stack)  = 	[]
;(push stk elem) = 	[elem . stk]
;(pop stk) = 		[stk1] if [stk] of the form [elem . stk1],  
;			[] otherwise
;(top stk) = 		[elem] if [stk] of the form [elem . stk1], 
;			[error] otherwise.
;(empty-stack? Stk) = 	[#t] if [stk] = [], 
;			[#f] otherwise

(define empty-stack
  (lambda ()
    (lambda () 'empty-stack)
    ))

(define push
  (lambda (val stk)
    (lambda () (list stk val)
      )
    ))

(define pop
  (lambda (stk)
    (lambda () ((car (stk)))
      )
    ))

(define top
  (lambda (stk)
    (cadr (stk))
    ))

(define empty-stack?
  (lambda (stk)
    (eqv? (stk) ((empty-stack)))
    ))
