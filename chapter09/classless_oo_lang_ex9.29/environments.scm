(module environments (lib "eopl.ss" "eopl") 
  
  ;; **Additions to this file
  ;; Updated init-env for lists by adding extend-env1
  ;; Updated init-env to declare initial 'object
  ;; Updated apply-env to handle lists, extend-env-rec**, extend-env-with-self-and-super
  
  (require "data-structures.scm")
  (require "store.scm")
  (provide init-env empty-env extend-env apply-env)

;;;;;;;;;;;;;;;; initial environment ;;;;;;;;;;;;;;;;
  
  ;; init-env : () -> Env
  ;; (init-env) builds an environment in which:
  ;; i is bound to a location containing the expressed value 1, 
  ;; v is bound to a location containing the expressed value 5, and 
  ;; x is bound to a location containing the expressed value 10.  
  ;; **Updated for lists
  ;; **Added 'object which is parent of all objects, no fields, no meth-env, no super.
  (define init-env 
    (lambda ()
      (extend-env1
       'object (newref (obj-val (new-object '() '() #f)))
      (extend-env1 
        'i (newref (num-val 1))
        (extend-env1
          'v (newref (num-val 5))
          (extend-env1
            'x (newref (num-val 10))
            (empty-env)))))))
  
  ;; **Added from classes for above code
  (define extend-env1
    (lambda (id val env)
      (extend-env (list id) (list val) env)))

;;;;;;;;;;;;;;;; environment constructors and observers ;;;;;;;;;;;;;;;;

  ;; **Updated to deal with lists
  ;; **Updated to deal with extend-env-rec**
  ;; **Updated to deal with extend-env-with-self-and-super
  (define apply-env
    (lambda (env search-var)
      (cases environment env
        (empty-env ()
          (eopl:error 'apply-env "No binding for ~s" search-var))
        (extend-env (bvars bvals saved-env)
                    (cond
                      ((location search-var bvars)
                       => (lambda (n)
                            (list-ref bvals n)))
                      (else
                       (apply-env saved-env search-var))))
        (extend-env-rec** (p-names b-varss p-bodies saved-env)
                          (cond
                            ((location search-var p-names)
                             => (lambda (n)
                                  (newref
                                   (proc-val
                                    (procedure
                                     (list-ref b-varss n)
                                     (list-ref p-bodies n)
                                     env)))))
                            (else
                             (apply-env saved-env search-var))))
        (extend-env-with-self-and-super (self super saved-env)
                                        (case search-var
                                          ((%self) self)
                                          ((%super) super)
                                          (else (apply-env saved-env search-var)))))))
  ;; location : Sym * Listof(Sym) -> Maybe(Int)
  ;; (location sym syms) returns the location of sym in syms or #f is
  ;; sym is not in syms.  We can specify this as follows:
  ;; if (memv sym syms)
  ;;   then (list-ref syms (location sym syms)) = sym
  ;;   else (location sym syms) = #f
  (define location
    (lambda (sym syms)
      (cond
        ((null? syms) #f)
        ((eqv? sym (car syms)) 0)
        ((location sym (cdr syms))
         => (lambda (n) 
              (+ n 1)))
        (else #f))))

  )
