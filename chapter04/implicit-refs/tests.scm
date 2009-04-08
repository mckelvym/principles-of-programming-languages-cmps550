(module tests mzscheme
  
  (provide test-list)
  ;;;;;;;;;;;;;;;; tests ;;;;;;;;;;;;;;;;
  
  (define test-list
    '(
      ;; keep getting procedure application: expected procedure, given: #(struct:print-stmt #(struct:plus-exp #(struct:var-exp x) #(struct:const-exp 1))); arguments were: ()
      ;; not sure what this is or how to debug?
      (book-ex-1-modified
       "var x; {x = 3; print +(x,1)}"
                 4)
      
      (book-ex-1 
       "var x,y; {x = 3; y = 4; print +(x,y)}"
                 7)

      (book-ex-2 
       "var x,y,z; {
x = 3; 
y = 4; 
z = 0; 
while not(zero?(x))
{ z = +(z,y); x = -(x,1)};
print z}"
                 12)
      (book-ex-3-modified1
       "var x; {
x = 3; 
var x; {x = 4};
print x}"
                 3)
      (book-ex-3-modified2
       "var x; {
x = 3; 
var x; {x = 4; print x};
}"
                 4)
      (book-ex-3-modified3
       "var x; {
x = 3; 
print x;
var x; {x = 4};
}"
                 3)
      (book-ex-4
       "var f,x; {
f = proc(x,y) *(x,y);
x = 3;
print (f 4 x)}"
                 12)
      ))
  )