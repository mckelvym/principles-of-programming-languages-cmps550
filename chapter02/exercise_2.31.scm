
; prefix-list ::= (prefix-exp)
; prefix-exp ::= Int
;           ::= - prefix-exp prefix-exp

; ( - - 3 2 - 4 - 12 7)
; (- (- 3 2) (- 4 (- 12 7)))
; Infix form ( 3 - 2 -  4 - 12 - 7)

; parse-exp::= List -> List x prefix-exp
; (parse-exp ()) = error
; (parse-exp (num . L)) = (L  (const-exp num))
; (parse-exp (- . L))
;      = (L2 (diff-exp op1 op2))
; where (parse-exp L) = (L1 op1)
;       (parse-exp L1) = (L2 op2)
;
; parse-prefix ::= List -> prefix-exp
;   (parse-prefix L) = e
;         where (parse-exp L) = (() e)
;            otherwise error

(define-datatype
  prefix-exp prefix-exp?
  (const-exp
   (num integer?))
  (diff-exp
   (operand1 prefix-exp?)
   (operand2 prefix-exp?)))


(define report-parse-error
  (lambda (msg)
    (begin
      ; print message here
      (newline)
      )
    ))

(define make-tuple (lambda (str exp) (list str exp)))
(define get-string (lambda (tup) (car tup)))
(define get-exp (lambda (tup) (cadr tup)))

(define parse-exp
  (lambda (lst)
    (cond 
     ((null? lst)
      (report-parse-error "immature termination"))
     ((number? (car lst))
      (make-tuple (cdr lst)
		  (const-exp (car lst))))
     ((eqv? (car lst) '-)
      (let* ((ret1 (parse-exp (cdr lst)))
	     (L1  (get-string ret1))
	     (op1 (get-exp ret1))
	     (ret2 (parse-exp L1))
	     (L2 (get-string ret2))
	     (op2 (get-exp ret2)))
	(make-tuple L2 
		    (diff-exp op1 op2))))
     (else (report-parse-error "incorrect data")))))



(define parse-prefix
  (lambda (lst)
    (let* ((retval (parse-exp lst))
	  (L (car retval))
	  (e (cadr retval)))
      (cond
       ((not (null? L))
	(report-parse-error "improper termination"))
       (else e)))))
