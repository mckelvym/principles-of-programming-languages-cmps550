(define identifier? symbol?)

(define-datatype Lc-exp  Lc-exp?
  (var-exp 
   (var identifier?))
  (lambda-exp
     (bound-var identifier?)
     (body Lc-exp?))
  (app-exp 
    (rator Lc-exp?)
    (rand Lc-exp?))
  )



(define parse-expression
 (lambda (exp)
  (cond ((symbol? exp) 
         (var-exp exp))
        ((pair? exp)
    	 (if (eqv? (car exp) 'lambda)
	     (lambda-exp
		(car (cadr exp))
		(parse-expression (caddr exp)))

	     (app-exp
		(parse-expression (car exp))
		(parse-expression (cadr exp)))
             )
         ))
   ))

(define unparse
   (lambda (lcexp)
     (cases Lc-exp lcexp
	(var-exp (var) var)
	(lambda-exp (bv   body)
	   (list 'lambda (list bv)
		(unparse body)))
	(app-exp (rator   rand)
	   (list (unparse rator) 
                 (unparse rand)))
       )
     ))

(define (occurs-free? Test-var exp)
  (cases Lc-exp exp
    (var-exp (var)
             (eqv? var Test-var)
             )
    (lambda-exp (var body)
                (and
                 (not
                  (eqv?
                   var Test-var))
                 (occurs-free? Test-var body)))
    (app-exp (rator rand)
             (or
              (occurs-free? Test-var rator)
              (occurs-free? Test-var rand))
             )
    ))
                   
