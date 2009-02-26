; LcExp ::=
;       Id
;       (lambda (Id) LcExp)
;       (LcExp LcExp)

; (var-exp sym) = sym
; (var-exp? lc) = (symbol? lc)
; (var-exp->var lc) = lc

; (lambda-exp sym lc) = (list 'lambda (list sym) lc)
; (lambda-exp? lc) = (and (list? lc) (eqv? (car lc) 'lambda))
; (lambda-exp->bound-var lc) = (car (cadr lc))
; (lambda-exp->body lc) = (caddr lc)

; (app-exp lc1 lc2) = (list lc1 lc2)
; (app-exp? lc) = (and (list? lc) (not (eqv? (car lc) 'lambda))))
; (app-exp->rator lc) = (car lc)
; (app-exp->rand lc) = (cdr lc)

