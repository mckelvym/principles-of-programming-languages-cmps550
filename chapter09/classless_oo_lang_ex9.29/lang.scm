(module lang (lib "eopl.ss" "eopl")                
  
  ;; language for PROTOTYPE-LANG
  
  ;; **Additions to this file:
  ;; Added sum-exp to grammar
  ;; Updated let-exp in grammar for multiple declarations
  ;; Updated proc-exp in grammar for multiple args
  ;; Updated call-exp in grammar for multiple args
  ;; Updated letrec-exp in grammar for multiple declarations
  ;; Added list-exp to grammar
  ;; Added extend-exp to grammar
  ;; Added a-method-decl to grammar
  ;; Added clone-exp to grammar
  ;; Added method-call-exp to grammar
  ;; Added super-call-exp to grammar
  ;; Added self-exp to grammar

  (require "drscheme-init.scm")
  
  (provide (all-defined))

  ;;;;;;;;;;;;;;;; grammatical specification ;;;;;;;;;;;;;;;;
  
  (define the-lexical-spec
    '((whitespace (whitespace) skip)
      (comment ("%" (arbno (not #\newline))) skip)
      (identifier
       (letter (arbno (or letter digit "_" "-" "?")))
       symbol)
      (number (digit (arbno digit)) number)
      (number ("-" digit (arbno digit)) number)
      ))
  
  (define the-grammar
    '((program (expression) a-program)

      (expression (number) const-exp)
      (expression
        ("-" "(" expression "," expression ")")
        diff-exp)
      
      ;; **Added 
      (expression
       ("+" "(" expression "," expression ")")
       sum-exp)
      ;;
      
      (expression
       ("zero?" "(" expression ")")
       zero?-exp)

      (expression
       ("if" expression "then" expression "else" expression)
       if-exp)

      (expression (identifier) var-exp)

      ;; **Added arbno for multiple assn
      (expression
       ("let" (arbno identifier "=" expression) "in" expression)
       let-exp)   

      ;; **Added separated list for multiple args
      (expression
       ("proc" "(" (separated-list identifier ",") ")" expression)
       proc-exp)

      ;; **Added arbno for multiple args
      (expression
       ("(" expression (arbno expression) ")")
       call-exp)

      ;; **Added arbno
      (expression
        ("letrec"
          (arbno identifier "(" (separated-list identifier ",") ")" "=" expression)
           "in" expression)
        letrec-exp)
      
      (expression
        ("begin" expression (arbno ";" expression) "end")
        begin-exp)

      ;; new for implicit-refs

      (expression
        ("set" identifier "=" expression)
        assign-exp)

      ;; **Added list
      (expression
       ("list" "(" (separated-list expression ",") ")" )
       list-exp)
      
      
      
      
      ;; **Added for Objects
      (expression
       ("extend" identifier
                 (arbno "field" identifier)
                 (arbno method-decl)
                 )
       extend-exp)
      
      ;; **Added for Objects
      (method-decl
        ("method" identifier 
          "("  (separated-list identifier ",") ")" 
          expression ";" ; Without ';', was causing "parser-generation: grammar not LL(1): shift conflict"
          )
        a-method-decl)
      
      ;; **Added for Objects
      (expression
       ("clone" identifier)
       clone-exp)
      
      ;; **Added for Objects
      (expression 
       ("send" expression identifier
               "(" (separated-list expression ",") ")" )
       method-call-exp)
      
      ;; **Added for Objects
      (expression
       ("super" identifier "(" (separated-list expression ",") ")" )
       super-call-exp)
      
      ;; **Added for Objects
      (expression
       ("self")
       self-exp)
      
      ))

  ;;;;;;;;;;;;;;;; sllgen boilerplate ;;;;;;;;;;;;;;;;
  
  (sllgen:make-define-datatypes the-lexical-spec the-grammar)
  
  (define show-the-datatypes
    (lambda () (sllgen:list-define-datatypes the-lexical-spec the-grammar)))
  
  (define scan&parse
    (sllgen:make-string-parser the-lexical-spec the-grammar))
  
  (define just-scan
    (sllgen:make-string-scanner the-lexical-spec the-grammar))
  
  )
