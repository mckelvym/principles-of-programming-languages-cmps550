(module interp (lib "eopl.ss" "eopl")
  
  ;; interpreter for the IMPLICIT-REFS language

  (require "drscheme-init.scm")

  (require "lang.scm")
  (require "data-structures.scm")
  (require "environments.scm")
  (require "store.scm")
  
  (provide result-of-program result-of value-of instrument-let instrument-newref)

;;;;;;;;;;;;;;;; switches for instrument-let ;;;;;;;;;;;;;;;;

  (define instrument-let (make-parameter #f))

  ;; say (instrument-let #t) to turn instrumentation on.
  ;;     (instrument-let #f) to turn it off again.

;;;;;;;;;;;;;;;; the interpreter ;;;;;;;;;;;;;;;;

  (define result-of-program 
    (lambda (pgm)
      (initialize-store!)
      (cases program pgm
        (a-program (stmt1)
          (result-of stmt1 (init-env))))))

  (define result-of
    (lambda (stmt env)
      (cases statement stmt
        (assign-statement (ident exp)
                          (let ((val (value-of exp env))
                                (ref (apply-env env ident)))
                            (setref! ref val))
                         )
        (print-statement (exp)
                    (let ((val1 (value-of exp env)))
                      (eopl:printf "~s" (expval->printable val1))
                      )
                    )
        (compound-statement (statements)
                            (for-each (lambda (a-stmt)
                                        (result-of a-stmt env))
                                      statements)
                            )
        (if-statement (exp stmt1 stmt2)
                 (let ((val1 (value-of exp env)))
                   (if (expval->bool val1)
                       (result-of stmt1 env)
                       (result-of stmt2 env))
                   )
                 )
        (while-statement (exp stmt1)
                         (whileloop exp stmt1 env)
                    )
        (block-statement (idents stmt1)
                         (result-of stmt1 
                                    (extend-env* 
                                     idents 
                                     (map (lambda (x) (newref (num-val -2147483648))) idents)
                                     env)
                                    )
                         )                   
        )
      )
    )
  
  (define whileloop
    (lambda (exp stmt env)
      (if (expval->bool (value-of exp env))
          (begin 
            (result-of stmt env)
            (whileloop exp stmt env)
            )
          env)
      )
    )
  
  ;; value-of : Exp * Env -> ExpVal
  ;; Page: 118, 119
  (define value-of
    (lambda (exp env)
      (cases expression exp

        ;\commentbox{ (value-of (const-exp \n{}) \r) = \n{}}
        (const-exp (num) (num-val num))

        ;\commentbox{ (value-of (var-exp \x{}) \r) 
        ;              = (deref (apply-env \r \x{}))}
        (var-exp (var) (deref (apply-env env var)))

        ;\commentbox{\diffspec}
        (diff-exp (exp1 exp2)
          (let ((val1 (value-of exp1 env))
                (val2 (value-of exp2 env)))
            (let ((num1 (expval->num val1))
                  (num2 (expval->num val2)))
              (num-val
                (- num1 num2)))))

        (add-exp (exp1 exp2)
          (let ((val1 (value-of exp1 env))
                (val2 (value-of exp2 env)))
            (let ((num1 (expval->num val1))
                  (num2 (expval->num val2)))
              (num-val
                (+ num1 num2)))))

        (multi-exp (exp1 exp2)
          (let ((val1 (value-of exp1 env))
                (val2 (value-of exp2 env)))
            (let ((num1 (expval->num val1))
                  (num2 (expval->num val2)))
              (num-val
                (* num1 num2)))))

        (not-exp (exp1)
          (let ((val1 (value-of exp1 env)))
            (if (expval->bool val1)
                (bool-val #f)
                (bool-val #t))))

        ;\commentbox{\zerotestspec}
        (zero?-exp (exp1)
          (let ((val1 (value-of exp1 env)))
            (let ((num1 (expval->num val1)))
              (if (zero? num1)
                (bool-val #t)
                (bool-val #f)))))
              
        ;\commentbox{\ma{\theifspec}}
        (if-exp (exp1 exp2 exp3)
          (let ((val1 (value-of exp1 env)))
            (if (expval->bool val1)
              (value-of exp2 env)
              (value-of exp3 env))))

        ;\commentbox{\ma{\theletspecsplit}}
        (let-exp (var exp1 body)       
          (let ((v1 (value-of exp1 env)))
            (value-of body
              (extend-env var (newref v1) env))))
        
        (proc-exp (var-list body)
          (proc-val (procedure var-list body env)))

        (call-exp (rator rand-list)
          (let ((proc (expval->proc (value-of rator env)))
                (arg-list (map (lambda (rand) (value-of rand env)) rand-list)))
            (apply-procedure proc arg-list)))

        (letrec-exp (p-names b-vars p-bodies letrec-body)
          (value-of letrec-body
            (extend-env-rec* p-names b-vars p-bodies env)))

        (begin-exp (exp1 exps)
          (letrec 
            ((value-of-begins
               (lambda (e1 es)
                 (let ((v1 (value-of e1 env)))
                   (if (null? es)
                     v1
                     (value-of-begins (car es) (cdr es)))))))
            (value-of-begins exp1 exps)))

        (assign-exp (var exp1)
          (begin
            (setref!
              (apply-env env var)
              (value-of exp1 env))
            (num-val 27)))

        )))


  ;; apply-procedure : Proc * ExpVal -> ExpVal
  ;; Page: 119

  ;; uninstrumented version
  ;;  (define apply-procedure
  ;;    (lambda (proc1 val)
  ;;      (cases proc proc1
  ;;        (procedure (var body saved-env)
  ;;          (value-of body
  ;;            (extend-env var (newref val) saved-env))))))
  
  ;; instrumented version
  (define apply-procedure
    (lambda (proc1 arg-list)
      (cases proc proc1
        (procedure (var-list body saved-env)
          (let ((val-list (map (lambda (arg) (newref arg)) arg-list)))
            (let ((new-env (extend-env* var-list val-list saved-env)))
              (if (instrument-let)
                (begin
                  (eopl:printf
                    "entering body of proc with env =~%")
                  (pretty-print (env->list new-env)) 
                  (eopl:printf "store =~%")
                  (pretty-print (store->readable (get-store-as-list)))
                  (eopl:printf "~%")))
              (value-of body new-env)))))))  

  ;; store->readable : Listof(List(Ref,Expval)) 
  ;;                    -> Listof(List(Ref,Something-Readable))
  (define store->readable
    (lambda (l)
      (map
        (lambda (p)
          (list
            (car p)
            (expval->printable (cadr p))))
        l)))

  )
  


  
