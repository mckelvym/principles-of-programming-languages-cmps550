; LcExp ::=
;       Id
;       (lambda (Id) LcExp)
;       (LcExp LcExp)

(define-datatype LcExp LcExp?
  (var-exp 
   (var identifier?))
  (lambda-exp 
   (bound-var identifier?)
   (body LcExp?))
  (app-exp 
   (rator LcExp?)
   (rand LcExp?))
  )

; Y = (var-exp 'x)
; (lambda-exp 'x Y)
; (lambda-exp 'x (var-exp 'x))
; (LcExp? Y)

; x 
; (var-exp 'x)

;(lambda-exp 'x 
;            (lambda-exp 'y
;                        (var-exp 'z)))

; checking which subtype of LcExp an exp is
(cases LcExp exp
  (var-exp (var) ..)
  (lambda-exp (bound-var body) ..)
  (app-exp (rator rand) ..)
  )

; occurs-free from chapter 1..
(define (occurs-free? test-var)
  (cases LcExp exp
  (var-exp (var) (eqv? var test-var))
  (lambda-exp (bound-var body) (and (not (eqv? var test-var)) (occurs-free? body)))
  (app-exp (rator rand) ..)
  )
  )