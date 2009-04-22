(module data-structures (lib "eopl.ss" "eopl")

  ;; **Additions to this file:
  ;; Add list-val as an expval
  ;; Add obj-val as an expval
  ;; Add expval->object
  ;; Updated proc datatype to handle multiple args
  ;; Updated environment datatype to handle multiple args, extend-env-rec**, extend-env-with-self-and-super
  ;; Updated env->list for extend-env-rec** and extend-env-with-self-and-super
  ;; Updated exvap->printable for num-val, bool-val, ref-val, obj-val, and list-val
  ;; Define identifier
  ;; Define object
  ;; Define method
  ;; Define objectfield
  ;; new-object
  ;; new-cloned-object
  ;; method-environment?
  ;; make-method-environment
  ;; find-method
  ;; object->fields
  ;; object->fieldnames
  ;; object->fieldrefs
  ;; object->method-env
  ;; object->super-obj-ref
  ;; object->super-obj
  ;; obj-ref->object
  ;; super-obj-ref->object
  ;; object-has-super?
  ;; append-field-names
  ;; fresh-identifier
  ;; maybe
  
  (require "lang.scm")                  ; for expression?
  (require "store.scm")                 ; for reference?

  (provide (all-defined))               ; too many things to list

;;;;;;;;;;;;;;;; expressed values ;;;;;;;;;;;;;;;;

;;; an expressed value is either a number, a boolean, a procval, or a
;;; reference. 

  
  ;; **Added list-val
  ;; **Added obj-val
  (define-datatype expval expval?
    (num-val
      (value number?))
    (bool-val
      (boolean boolean?))
    (proc-val 
      (proc proc?))
    (ref-val
      (ref reference?))
    (obj-val
     (obj object?))
    (list-val
     (lst (list-of expval?)))
    )

;;; extractors:

  (define expval->num
    (lambda (v)
      (cases expval v
	(num-val (num) num)
	(else (expval-extractor-error 'num v)))))

  (define expval->bool
    (lambda (v)
      (cases expval v
	(bool-val (bool) bool)
	(else (expval-extractor-error 'bool v)))))

  (define expval->proc
    (lambda (v)
      (cases expval v
	(proc-val (proc) proc)
	(else (expval-extractor-error 'proc v)))))

  (define expval->ref
    (lambda (v)
      (cases expval v
        (ref-val (ref) ref)
        (else (expval-extractor-error 'reference v)))))

  ;; **Added
  ;; ExpVal -> Object
  (define expval->object
    (lambda (v)
      (cases expval v
        (obj-val (obj) obj)
        (else (expval-extractor-error 'object v)))))

  (define expval-extractor-error
    (lambda (variant value)
      (eopl:error 'expval-extractors "Looking for a ~s, found ~s"
	variant value)))

;;;;;;;;;;;;;;;; procedures ;;;;;;;;;;;;;;;;

  ;; **Updated to handle multiple args
  (define-datatype proc proc?
    (procedure
      (bvars (list-of symbol?))
      (body expression?)
      (env environment?)))

  ;; **Updated to handle multiple args
  ;; **Added extend-env-rec** from CLASSES
  ;; **Added extend-env-with-self-and-super from CLASSES
  (define-datatype environment environment?
    (empty-env)
    (extend-env 
      (bvars (list-of symbol?))
      (bvals (list-of reference?))                 ; new for implicit-refs
      (saved-env environment?))
    (extend-env-rec**
      (proc-names (list-of symbol?))
      (b-varss (list-of (list-of symbol?)))
      (proc-bodies (list-of expression?))
      (saved-env environment?))
    (extend-env-with-self-and-super
     (self object?)
     (super object?)
     (saved-env environment?))
    )

  ;; env->list : Env -> List
  ;; used for pretty-printing and debugging
  ;; **Updated for extend-env-rec**
  ;; **Updated for extend-env-with-self-and-super
  (define env->list
    (lambda (env)
      (cases environment env
	(empty-env () '())
	(extend-env (sym val saved-env)
	  (cons
	    (list sym val)              ; val is a denoted value-- a
                                        ; reference. 
	    (env->list saved-env)))
	(extend-env-rec** (p-names b-varss p-bodies saved-env)
	  (cons
	    (list 'letrec p-names '...)
	    (env->list saved-env)))
        (extend-env-with-self-and-super (self super-name saved-env)
                                        (cons
                                         (list 'self self 'super super-name)
                                         (env->list saved-env)))
        )))

  ;; expval->printable : ExpVal -> List
  ;; returns a value like its argument, except procedures get cleaned
  ;; up with env->list 
  ;; **Updated for num-val
  ;; **Updated for bool-val
  ;; **Updated for ref-val
  ;; **Updated for obj-val
  ;; **Updated for list-val
  (define expval->printable
    (lambda (val)
      (cases expval val
        (num-val (n)
             n)
        (bool-val (b)
                  (if b 'TRUE 'FALSE))
	(proc-val (p)
	  (cases proc p
	    (procedure (var body saved-env)
	      (list 'procedure var '... (env->list saved-env)))))
        (ref-val (r)
                 'reference)
        (obj-val (o)
                 (list 'object 
                       (list 'fieldnames (object->fieldnames o))
                       (list 'fieldvals 
                             (map (lambda (x) 
                                    (if (expval? (deref x))
                                        (expval->printable (deref x))
                                        'null)
                                    )
                                  (object->fieldrefs o))
                             )
                       (list 'methods 
                             (map (lambda (x)
                                    (list (car x) ': (cadr x)))
                                  (object->method-env o)
                             )
                             )
                       ))
        (list-val (l)
                  (map (lambda (x) (expval->printable x)) l))
	(else val))))
  
  
  
  
  ;; **** OBJECT RELATED ****
  ;; **** NEW ADDITIONS FOR PROTOTYPE LANG ****
  (define identifier? symbol?)
  
  ;; ListOf(Objectfield) x MethodEnv x (Reference | Bool) -> Object
  (define-datatype object object?
    (an-object
     (fields (list-of objectfield?))
     (method-env method-environment?)
     (super-obj (maybe reference?))
     )
    )
    
  ;; ListOf(Sym) x Expression x ListOf(Sym) x (Reference | Bool) -> Method
  (define-datatype method method?
    (a-method
     (vars (list-of symbol?))
     (body expression?)
     (field-names (list-of symbol?))
     (super-obj (maybe reference?))
     ))
  
  ;; Sym x Reference -> Objectfield
  (define-datatype objectfield objectfield?
    (an-objectfield
     (fieldname symbol?)
     (fieldref reference?)
     )
    )
  
  ;; MethodDecl = Identifier x ListOf(Identifier) x Expression
  ;; ListOf(Sym) x ListOf(MethodDecl) x Reference -> Object
  (define new-object
    (lambda (fields methods super-obj-ref)
      (an-object 
       (map (lambda (f)
              (an-objectfield f (newref 'uninitialized-field)))
            fields)
       (make-method-environment methods 
                                (if (not super-obj-ref)
                                    '()
                                    (append-field-names (object->fieldnames (super-obj-ref->object super-obj-ref)) 
                                                    fields))
                                super-obj-ref
                                )
       super-obj-ref)))
  
  ;; ListOf(Objectfield) x MethodEnv x Reference -> Object
  (define new-cloned-object
    (lambda (fields method-env super-obj-ref)
      (an-object 
       (map (lambda (f)
              (cases objectfield f
                (an-objectfield (fieldname fieldref)
                                (an-objectfield fieldname (newref (deref fieldref))))
                ))
            fields)
       method-env
       super-obj-ref)))
  
  ;;;;;;;;;;;;;;;; method environments ;;;;;;;;;;;;;;;;

  ;; a method environment looks like ((method-name method) ...)
  (define method-environment?
    (list-of 
      (lambda (p)
        (and 
          (pair? p)
          (symbol? (car p))
          (method? (cadr p))))))
  
  ;; MethodDecl = Identifier x ListOf(Identifier) x Expression
  ;; ListOf(MethodDecl) x ListOf(Sym) x Reference -> MethodEnv
  (define make-method-environment
    (lambda (methods field-names super-obj-ref)
      (map (lambda (meth-decl)
             (cases method-decl meth-decl
               (a-method-decl (method-name method-args method-body)
                            (list method-name (a-method method-args method-body field-names super-obj-ref)))))
           methods)
      ))
  
  ;; Object x Sym -> Method | ??
  (define find-method
    (lambda (obj method-name)
      (let ((method-env (object->method-env obj)))
        (cond
          ((assq method-name method-env) => cadr)
          ((object-has-super? obj)
           (find-method (object->super-obj obj) method-name))
          (else (report-method-not-found method-name))))
      ))
  
  (define report-method-not-found
    (lambda (name)
      (eopl:error 'find-method "unknown method ~s" name)))

  ;;;;;;;;;;;;;;;; selectors ;;;;;;;;;;;;;;;;
  
  ;; Object -> ListOf(ObjectField)
  (define object->fields
    (lambda (obj)
      (cases object obj
        (an-object (fields method-env super-obj-ref)
                   fields)
        )
      ))
  
  ;; Object -> ListOf(Sym)
  (define object->fieldnames
    (lambda (obj)
      (cases object obj
        (an-object (fields method-env super-obj-ref)
                   (if (object-has-super? obj)
                       (append
                        (map (lambda (f)
                               (cases objectfield f
                                 (an-objectfield (name ref)
                                                 name)))
                             fields)
                        (object->fieldnames (object->super-obj obj)))
                       (map (lambda (f)
                              (cases objectfield f
                                (an-objectfield (name ref)
                                                name)))
                            fields)
                       )
                   )
        )
      ))
 
  ;; Object -> ListOf(Reference)
  (define object->fieldrefs
    (lambda (obj)
      (cases object obj
        (an-object (fields method-env super-obj-ref)
                   (if (object-has-super? obj)
                       (append
                        (map (lambda (f)
                               (cases objectfield f
                                 (an-objectfield (name ref)
                                                 ref)))
                             fields)
                        (object->fieldrefs (object->super-obj obj)))
                       (map (lambda (f)
                              (cases objectfield f
                                (an-objectfield (name ref)
                                                ref)))
                            fields)
                       )
                   )
        )
      ))
  
  ;; Object -> MethodEnv
  (define object->method-env
    (lambda (obj)
      (cases object obj
        (an-object (fields method-env super-obj-ref)
                   method-env)
        )
      ))

  ;; Object -> Reference
  (define object->super-obj-ref
    (lambda (obj)
      (cases object obj
        (an-object (fields method-env super-obj-ref)
                   super-obj-ref)
        )
      ))
  
  ;; Object -> Object
  (define object->super-obj
    (lambda (obj)
      (cases object obj
        (an-object (fields method-env super-obj-ref)
                   (expval->object (deref super-obj-ref))
                   )
        )
      ))
  
  ;; Reference -> Object | Bool
  (define obj-ref->object
    (lambda (ref)
      (if (not ref)
          ref
          (expval->object (deref ref))
          )
      )
    )
  
  ;; Reference -> Object
  (define super-obj-ref->object
    (lambda (ref)
      (expval->object (deref ref))
      )
    )
  
  ;; Object -> Bool
  (define object-has-super?
    (lambda (obj)
      (cases object obj
         (an-object (fields method-env super-obj-ref)
                    (reference? super-obj-ref)
                   )
        )
      ))
  
  ;; ListOf(Sym) x ListOf(Sym) -> ListOf(Sym)
  (define append-field-names
    (lambda (super-fields new-fields)
      (cond
        ((null? super-fields) new-fields)
        (else
         (cons 
          (if (memq (car super-fields) new-fields)
              (fresh-identifier (car super-fields))
              (car super-fields))
          (append-field-names
           (cdr super-fields) new-fields))))))
  
  ;; Sym x Number -> Sym
  (define fresh-identifier
    (let ((sn 0))
      (lambda (identifier)  
        (set! sn (+ sn 1))
        (string->symbol
         (string-append
          (symbol->string identifier)
          "%"             ; this can't appear in an input identifier
          (number->string sn))))))
  
  ;; Pred | ?? -> Bool
  (define maybe
    (lambda (pred)
      (lambda (v)
        (or (not v) (pred v)))))

)