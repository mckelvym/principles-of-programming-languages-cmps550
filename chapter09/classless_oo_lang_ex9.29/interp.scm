(module interp (lib "eopl.ss" "eopl")
  
  ;; **Additions to this file:
  ;; Added sum-exp to value-of
  ;; Updated value-of: let-exp, proc-exp, call-exp, letrec-exp now handle multiple arguments/declarations.
  ;; Added list-exp to value-of
  ;; Additions to value-of for objects: extend-exp, clone-exp, method-call-exp, super-call-exp, self-exp
  ;; Added deep-clone
  ;; Added apply-method
  ;; Updated apply-procedure for multiple args
  ;; Added values-of-exps
  
  (require "drscheme-init.scm")

  (require "lang.scm")
  (require "data-structures.scm")
  (require "environments.scm")
  (require "store.scm")
  
  (provide value-of-program value-of instrument-let instrument-newref)

;;;;;;;;;;;;;;;; switches for instrument-let ;;;;;;;;;;;;;;;;

  (define instrument-let (make-parameter #f))

  ;; say (instrument-let #t) to turn instrumentation on.
  ;;     (instrument-let #f) to turn it off again.

;;;;;;;;;;;;;;;; the interpreter ;;;;;;;;;;;;;;;;

  ;; value-of-program : Program -> ExpVal
  (define value-of-program 
    (lambda (pgm)
      (initialize-store!)
      (cases program pgm
        (a-program (exp1)
          (value-of exp1 (init-env))))))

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
        
        ;; **Added 
        (sum-exp (exp1 exp2)
          (let ((val1 (value-of exp1 env))
                (val2 (value-of exp2 env)))
            (let ((num1 (expval->num val1))
                  (num2 (expval->num val2)))
              (num-val
                (+ num1 num2)))))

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

        ;; **Updated 
        (let-exp (vars exps body)       
                 (let ((new-env
                        (extend-env
                         vars
                         (map newref (values-of-exps exps env))
                         env)))
                   (value-of body new-env)))
        
        ;; **Updated
        (proc-exp (bvars body)
          (proc-val (procedure bvars body env)))

        ;; **Updated
        (call-exp (rator rands)
          (let ((proc (expval->proc (value-of rator env)))
                (args (values-of-exps rands env)))
            (apply-procedure proc args)))

        ;; **Updated
        (letrec-exp (p-names b-varss p-bodies letrec-body)
          (value-of letrec-body
            (extend-env-rec** p-names b-varss p-bodies env)))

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
            (num-val 42)))
        
        ;; **Added
        (list-exp (exps)
                  (list-val
                   (values-of-exps exps env)))
        
        ;; **Added for objects
        (extend-exp (obj-name fields methods)
                    (let ((super-obj-ref (apply-env env obj-name)))
                      (let ((super-obj (obj-ref->object super-obj-ref)))
                        (if (or (object? super-obj)
                                (not super-obj))
                            (obj-val (new-object fields methods super-obj-ref))))))
        
        ;; **Added for objects
        (clone-exp (obj-name)
                   (deref (deep-clone (apply-env env obj-name))))
        
        ;; **Added for objects
        (method-call-exp (obj-exp method-name rands)
                         (let ((args (values-of-exps rands env))
                               (obj (value-of obj-exp env)))
                           (apply-method
                            (find-method (if (object? obj) obj (expval->object obj)) method-name)
                            (if (object? obj) obj (expval->object obj))
                            args
                            env)
                           ))
        
        ;; **Added for objects
        (super-call-exp (method-name rands)
                        (let ((args (values-of-exps rands env))
                              (obj (apply-env env '%self)))
                          (let ((super (apply-env env '%super)))
                            (apply-method
                             (find-method super method-name)
                             obj
                             args
                             env))
                          ))
        
        ;; **Added for objects
        (self-exp ()
                  (apply-env env '%self))       

        )))

  ;; Reference -> Object
  ;; Makes a deep clone of an object but does not preserve field state
  (define deep-clone
    (lambda (obj-ref)
      (if (reference? obj-ref)
          (let ((obj (obj-ref->object obj-ref)))
            (cases object obj
              (an-object (fields method-env super-obj-ref)
                         (newref (obj-val (new-cloned-object 
                                           (object->fields obj) 
                                           method-env 
                                           (deep-clone super-obj-ref))))
                         )))
          (newref (obj-val (new-object '() '() #f))))
      ))

  ;; Method x Object x ListOf(Sym) x Environment -> ExpVal
  (define apply-method
    (lambda (m self args env)
      (cases method m
        (a-method (vars body field-names super-obj-ref)
                  (value-of body
                            (extend-env vars (map newref args)
                                        (extend-env-with-self-and-super
                                         self (obj-ref->object super-obj-ref)
                                         (extend-env field-names
                                                     (object->fieldrefs self)
                                                     env
                                                     )
                                         )
                                        )
                            )
                  ))
      ))
  
  ;; apply-procedure : Proc * ExpVal -> ExpVal
  ;; instrumented version
  ;; **Updated for multiple args
  (define apply-procedure
    (lambda (proc1 args)
      (cases proc proc1
        (procedure (vars body saved-env)
                   (let ((new-env
                          (extend-env
                            vars
                            (map newref args)
                            saved-env)
                           ))                  ;; replace saved-env
                     (if (instrument-let)
                         (begin
                           (eopl:printf
                            "entering body of proc ~s with env =~%"
                            vars)
                           (pretty-print (env->list new-env)) 
                           (eopl:printf "store =~%")
                           (pretty-print (store->readable (get-store-as-list)))
                           (eopl:printf "~%")))
                     (value-of body new-env))
                   )
        )
      ))
  
  ;; **Added
  ;; ListOf(Expression) x Env -> ListOf(ExpVal)
  (define values-of-exps
    (lambda (exps env)
      (map 
       (lambda (exp) (value-of exp env))
       exps)))
        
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
  


  
