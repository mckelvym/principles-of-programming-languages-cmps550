; Env = (empty-env) | (extend-env var val env)
; var = sym

; empty-env: () -> env
(define empty-env
  (lambda ()
    (list 'empty-env)
    ))

; extend-env: var x val x env -> env
(define extend-env
  (lambda (var val env)
    (list 'extend-env var val env)
    ))

; extend-env*: var+ x val+ x env -> env
; Takes a list of variables, a list of values of the same length, and an environment, and specified by
; (extend-env* '(var1 ... vark) '(val1 ... valk) env) = g, where g(var) = vali if var = vari for some i such that 1 <= i <= k; f(var) otherwise
(define extend-env*
  (lambda (list-of-var list-of-val env)
    (cond
      ((not (eqv? (length list-of-var) (length list-of-val)))
       report-var-val-length-mismatch)
      ((null? list-of-var)
       env)
      (else (extend-env* (cdr list-of-var) (cdr list-of-val)
       (extend-env (car list-of-var) (car list-of-val) env)))
      )
    ))

; apply-env: env x var -> val
(define apply-env
  (lambda (env search-var)
    (cond
      ((eqv? (car env) 'empty-env)
       (report-no-binding-found search-var))
      ((eqv? (car env) 'extend-env)
       (let ((saved-var (cadr env))
             (saved-val (caddr env))
             (saved-env (cadddr env)))
         (if (eqv? search-var saved-var)
             saved-val
             (apply-env saved-env search-var))))
      (else
       (report-invalid-env env)))))

(define report-no-binding-found
  (lambda (search-var)
    (eopl:error 'apply-env "No binding for ~s" search-var)))

(define report-invalid-env
  (lambda (env)
    (eopl:error 'apply-env "Bad environment: ~s" env)))

(define report-var-val-length-mismatch
  (lambda ()
    (eopl:error 'extend-env* "Variable length doesn't match value length")))

; list-length: List -> Int
; Usage: (list-length lst) = the length of lst
(define list-length
  (lambda (lst)
    (if (null? lst)
        0
        (+ 1 (list-length (cdr lst))))
    ))

