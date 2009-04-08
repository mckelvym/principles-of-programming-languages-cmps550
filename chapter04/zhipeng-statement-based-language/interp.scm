(module interp (lib "eopl.ss" "eopl")
  
  ;; interpreter for the IMPLICIT-REFS language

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

  ;; value-of-program : Program -> Void ; For statement ,we return nothing 
  ;; Change the the program definition to statement
   (define value-of-program 
    (lambda (pgm)
      (initialize-store!)
      (cases program pgm
        (a-program (statement)
          (result-of statement (init-env)))))) 
  
  	;; result-of statement 
    ;; Statement * Env -> void
	(define result-of 
	 (lambda (stmt env)
    	(cases statement stmt
      		(assign-statement (id expression)
        		(setref!
         		 (apply-env env id)
         		 (value-of expression env)))
      		(print-statement (expression)
       		 	(write (expval->printable (value-of expression env)))
       		 	(newline))
      		(compound-statement (stmts)
       		 (for-each
         		 (lambda (stmt)
           	 	 (result-of stmt env))
          		stmts))
     		 (if-statement (expression true-stmt false-stmt)
       			 (if (expval->bool (value-of expression env))
         		   (result-of true-stmt env)
         		   (result-of false-stmt env)))
                (while-statement (expression stmt)
        		(let loop ()
          			(if (expval->bool (value-of expression env))
            		(begin
              			(result-of stmt env)
              	(loop)))))
      		 (block-statement (ids stmt)
        		(result-of stmt           		
				  (extend-env* ids (map (lambda (id) (newref (num-val 0))) ids) env)
			)))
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
		; add expression here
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
                     ;(eopl:printf
                    ; "env= ~s exp2= ~s val2= ~s store= ~s"
                    ;env exp2 val2 ( get-store-as-list) )
            (let ((num1 (expval->num val1))
                  (num2 (expval->num val2)))
              (num-val
                (* num1 num2)))))

        ;\commentbox{\zerotestspec}
        (zero?-exp (exp1)
          (let ((val1 (value-of exp1 env)))
            (let ((num1 (expval->num val1)))
              (if (zero? num1)
                (bool-val #t)
                (bool-val #f)))))
        
	    (not?-exp (exp1) 
		  ( let ((val1 (value-of exp1 env)))
			 (if (expval->bool val1)
			   (bool-val (not val1))
               (bool-val #t)
			 )
		  )
		)
               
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
        
        (proc-exp (vars body)
          (proc-val (procedure vars body env)))

        (call-exp (rator rands)
          (let ((proc (expval->proc (value-of rator env)))
                (arg (map (lambda (rand) (value-of rand env)) rands)))
            ; (eopl:printf
            ;        "rands=~s arg=~s"
            ;        rands arg) 
            (apply-procedure proc arg)
            ))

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
    (lambda (proc1 args) ; here args becomes a list of arguments
      (cases proc proc1
        (procedure (vars body saved-env)
          ; (eopl:printf
          ;         "In apply-procedure, Args=~s"
          ;         args)
          (let ((reflist (map (lambda (arg) (newref arg)) args)))
            (let ((new-env (extend-env* vars reflist saved-env)))
             
              (if (instrument-let)
                (begin
                  (eopl:printf
                    "entering body of proc ~s with env =~%"
                    args)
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
  


  
