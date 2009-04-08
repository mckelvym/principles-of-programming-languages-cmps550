(module tests mzscheme
  
    (require "data-structures.scm")  ; for expval constructors
  
  (provide test-list)
  ;;;;;;;;;;;;;;;; tests ;;;;;;;;;;;;;;;;
  
  (define test-list
    '(

      (t1
       "print 5"
       5)
      
      (t2
       "var x; print x"
       -2147483648)
      
      (t3
       "var x; { x = 20; print x }"
       20)
      
      (t4-book-ex-1-modified
       "var x; {x = 3; print +(x,1)}"
       4)
      
      (t5-book-ex-1 
       "var x,y; {x = 3; y = 4; print +(x,y)}"
       7)

      (t6-book-ex-2 
       "var x,y,z; { x = 3; y = 4; z = 0; while not(zero?(x)) { z = +(z,y); x = -(x,1)}; print z}"
       12)
      
      (t7-book-ex-3-modified1
       "var x; { x = 3; var x; {x = 4}; print x}"
       3)
      
      (t8-book-ex-3-modified2
       "var x; { x = 3; var x; {x = 4; print x} }"
       4)
      
      (t9-book-ex-3-modified3
       "var x; { x = 3; print x; var x; {x = 4} }"
       3)
      
      (t10-book-ex-3
       "var x; { x = 3; print x; var x; {x = 4; print x}; print x}"
       3) ;; 3, 4, 3
      
      (book-ex-4
       "var f,x; { f = proc(x,y) *(x,y); x = 3; print (f 4 x)}"
       12)
      ))
  )