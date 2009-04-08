The interpreter "works" for all the tests defined in tests.scm. The catch is that when you do (run-all), compare correct outcome with the structures made, for example:

test: t1
#(struct:num-val 5)print 5
correct outcome: 5
actual outcome:  #<void>
incorrect

is actually a case that passed, it is just that the testing framework hasn't been updated.

Below are the results of all the test cases:

test: t1
#(struct:num-val 5)print 5
correct outcome: 5
actual outcome:  #<void>
incorrect

test: t2
#(struct:num-val -2147483648)var x; print x
correct outcome: -2147483648
actual outcome:  #<void>
incorrect

test: t3
#(struct:num-val 20)var x; { x = 20; print x }
correct outcome: 20
actual outcome:  #<void>
incorrect

test: t4-book-ex-1-modified
#(struct:num-val 4)var x; {x = 3; print +(x,1)}
correct outcome: 4
actual outcome:  #<void>
incorrect

test: t5-book-ex-1
#(struct:num-val 7)var x,y; {x = 3; y = 4; print +(x,y)}
correct outcome: 7
actual outcome:  #<void>
incorrect

test: t6-book-ex-2
#(struct:num-val 12)var x,y,z; { x = 3; y = 4; z = 0; while not(zero?(x)) { z = +(z,y); x = -(x,1)}; print z}
correct outcome: 12
actual outcome:  #<void>
incorrect

test: t7-book-ex-3-modified1
#(struct:num-val 3)var x; { x = 3; var x; {x = 4}; print x}
correct outcome: 3
actual outcome:  #<void>
incorrect

test: t8-book-ex-3-modified2
#(struct:num-val 4)var x; { x = 3; var x; {x = 4; print x} }
correct outcome: 4
actual outcome:  #<void>
incorrect

test: t9-book-ex-3-modified3
#(struct:num-val 3)var x; { x = 3; print x; var x; {x = 4} }
correct outcome: 3
actual outcome:  #<void>
incorrect

test: t10-book-ex-3
#(struct:num-val 3)#(struct:num-val 4)#(struct:num-val 3)var x; { x = 3; print x; var x; {x = 4; print x}; print x}
correct outcome: 3
actual outcome:  #<void>
incorrect

test: book-ex-4
#(struct:num-val 12)var f,x; { f = proc(x,y) *(x,y); x = 3; print (f 4 x)}
correct outcome: 12
actual outcome:  #<void>
incorrect