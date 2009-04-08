Major Modifications

1 . lang.scm 
    
  Change the definition of the language

    '((program (statement) a-program)

    (statement
      (identifier "=" expression)
      assign-statement)
    (statement
      ("print" expression)
      print-statement)
    (statement
      ("{" (separated-list statement ";") "}")
      compound-statement)
    (statement
      ("if" expression statement statement)
      if-statement)
    (statement
      ("while" expression statement)
      while-statement)
    (statement
      ("var" (separated-list identifier ",") ";" statement)
      block-statement)


       ; add for execute adding operation
      (expression
        ("+" "(" expression "," expression ")")
        add-exp)
	  ; add for multiply operation
       (expression
	      ("*" "(" expression "," expression ")")
        multi-exp)

      ; add not operation
	(expression 
	 ("not" "(" expression ")")
		not?-exp)



2. Interp.scm

a .Change the way to parse the language 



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
              					(loop)
					)
				)
			)
		)
      		 (block-statement (ids stmt)
        		(result-of stmt           		
				  (extend-env* ids (map (lambda (id) (newref (num-val 0))) ids) env)
			)))
             )
			 
           )

b. Change the way to call the procedure to allow mutiple arguments


 (define apply-procedure
    (lambda (proc1 args) ; here args becomes a list of arguments
      (cases proc proc1
        (procedure (vars body saved-env)
     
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


c. Change the signature of call-exp to allow multiple arguments. 

  (call-exp (rator rands)
          (let ((proc (expval->proc (value-of rator env)))
                (arg (map (lambda (rand) (value-of rand env)) rands)))
           
            (apply-procedure proc arg)
            ))



3. data-structure.scm

Add extend-env* to allow extend list of syms, vals to the environment

 (define extend-env*
    (lambda (syms vals old-env)
      (let ((vars-len (length syms))
            (vals-len (length vals)))
        (cond ((> vars-len vals-len)
               (eopl:error 'extend-env* "Too few values (~s for ~s)"
                           vals-len vars-len))
              ((< vars-len vals-len)
               (eopl:error 'extend-env* "Too many values (~s for ~s)"
                           vals-len vars-len))
              (else
      			(if (null? syms)
          			old-env
          		(extend-env 
            		(car syms) 
            		(car vals) 
            		(extend-env* (cdr syms) (cdr vals) old-env)))))
                
				 )))


Test Cases:

(run "var x,y; {x = 3; y = 4; print +(x,y)}") % Example 1
(run "var x,y,z; {x = 3; % Example 2
	y = 4;
	z = 0;
	while not(zero?(x))
	{z = +(z,y); x = -(x,1)};
	print z}")
(run " var x; {x = 3; % Example 3
	print x;
	var x; {x = 4; print x};
	print x}")

(run "var f,x; {f = proc(x,y) *(x,y); % Example 4
x = 3;
print (f 4 x)}")





			 
