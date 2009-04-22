(module tests mzscheme
  
  (provide test-list)
  ;;;;;;;;;;;;;;;; tests ;;;;;;;;;;;;;;;;
  
  (define test-list
    '(
  
      ;; test of multi arg procs
      (multi-arg-proc "let p = proc (x,y) +(y, x) in (p 2 2)" 4)

      ;; test of multi arg procs and multi decl lets
      (multi-arg-proc-and-multi-decl-let "let p = proc (x,y) +(y, x) f = 2 in (p 2 2)" 4)

      ;; test of lists
      (lists "let p = list (+(2,2), 5) in p" (4 5))

      ;; test of extending an object and sending a message
      (create-obj-and-call-method 
       "let 
              o1 = extend object 
              field i 
              field j 
              method meth (arg) arg; 
       in 
              send o1 meth(45)" 
       45)
      
      ;; test of extending an object, cloning, and sending a message
      (create-and-clone-obj-and-call-method-1 
       "let
              o1 = extend object 
              field i 
              field j 
              method meth (arg) arg; 
       in 
              let 
                     o2 = clone o1 
              in 
                     send o2 meth(45)"
       45)
      
      ;; same as above
      (create-and-clone-obj-and-call-method-2 
       "let
              o1 = extend object 
              field i 
              field j 
              method meth (arg) +(arg,1); 
       in 
              let 
                     o2 = clone o1 
              in 
                     send o2 meth(45)"
       46)
      
      ;; test of inheritance through 3 extensions, a clone, and a message pass
      (inheritance-1
       "let 
              o1 = extend object 
              method meth (arg) +(arg,1); 
       in 
              let 
                     o2 = extend o1 
              in 
                     let 
                            o3 = extend o2 
                     in 
                            let 
                                   o4 = clone o3 
                            in 
                                   send o4 meth(2)"
       3)
      
      ;; test of setting and getting object field.
      (field-setting-1
       "let 
              o1 = extend object 
              field fld 
              method getfield () fld; 
              method setfield (val) set fld = val; 
       in 
              begin 
                     send o1 setfield(9); 
                     send o1 getfield() 
              end"
       9)
      
      ;; same as above but with a clone in between to make sure objects are different
      (cloning-1
       "let 
              o1 = extend object 
              field fld 
              method getfield () fld; 
              method setfield (val) set fld = val; 
       in 
              begin 
                     send o1 setfield(1); 
                     let 
                            o2 = clone o1 
                     in 
                            begin 
                                   send o2 setfield(11); 
                                   list (send o1 getfield(), send o2 getfield())
                            end 
              end"
       (1 11))
      
      ;; this demonstrates that a clone makes a deep copy of an object, and copies the state also (fields)
      (cloning-2
       "let 
c = extend object 
field x 
method setx(arg) set x = arg; 
method getx() x;
in
let c0 = extend c 
method setx(arg) set x = arg; 
method getx() super getx();
in
begin
send c0 setx(1);
let c1 = clone c0
in
begin
send c0 setx(2);
list(send c0 getx(), send c1 getx())
end
end"
       (2 1))
      
      ;; test of inheritance by setting lexically visible field.
      (parent-fields-1
       "let 
              o1 = extend object 
              field fld 
              method getfield () fld; 
              method setfield (val) set fld = val; 
       in 
              let 
                     o2 = extend o1 
                     method setfield (val) set fld = +(val,1); 
                     method getfield () fld; 
              in 
                     begin 
                            send o2 setfield(11); 
                            send o2 getfield() 
                     end"
       12)
      
      ;; test of inheritance by using lexically visible methods, super
      (super-parent-fields-1
       "let 
              o1 = extend object 
              field fld 
              method getfield () fld; 
              method setfield (val) set fld = val; 
       in 
              let 
                     o2 = extend o1 
                     method setfield (val) super setfield(val); 
                     method getfield () super getfield(); 
              in 
                     begin 
                            send o2 setfield(11); 
                            send o2 getfield() 
                     end"
       11)
      
      ;; sample program 1 from documentation doc.
      (sample-prog-1
       "let 
              o1 = extend object
              field i
	      method set-i (new-i)
	             begin
                            set i = new-i
                     end;
              method get-i ()
                     i;
       in 
              begin
                     send o1 set-i (5);
                     send o1 get-i ()
              end" 
       5)
      ;; sample program 2 from documentation doc.
      (sample-prog-2
       "let 
              o1 = extend object
              field i
              method set-i (new-i)
                     begin
                            set i = new-i
                     end;
              method get-i ()
                     i;
       in 
              let 
                     o2 = clone o1
              in
                     begin
                            send o1 set-i (5);
                            send o2 set-i (6);
                            list(send o1 get-i (), send o2 get-i ())
                     end"
       (5 6))
      
      ;; figure 9.1 page 327 – modified to run with new language
      ;; simple oo program demonstrating stateness of objects
      (figure-9.1-simple-oo-prog
       "let 
              c1 = extend object 
              field i 
              field j 
              method init (x) begin set i = x; set j = -(0,x) end; 
              method countup(d) begin set i = +(i,d); set j = -(j,d) end;
              method getstate() list(i,j);
       in
              let 
                     t1 = 0 
                     t2 = 0 
              in
                     begin
                            send c1 init(3);
                            set t1 = send c1 getstate();
                            send c1 countup(2);
                            set t2 = send c1 getstate();
                            list(t1,t2)
                     end"
       ((3 -3) (5 -5)))
      
      ;; figure 9.2 page 328 – modified to run with new language
      ;; demonstrates the use of dynamic dispatch
      (figure-9.2-dynamic-dispatch
       "let 
              IN = extend object 
              field left
              field right
              method init (l, r) begin set left = l; set right = r end; 
              method sum() +(send left sum(), send right sum());
       in
              let 
                     LN = extend object
                     field value
                     method init (v) set value = v;
                     method sum() value;
              in
                     let
                            ln1 = clone LN
                            ln2 = clone LN
                            ln3 = clone LN
                            in1 = clone IN
                            in2 = clone IN
                     in
                            begin
                                   send ln1 init(3);
                                   send ln2 init(4);
                                   send ln3 init(5);
                                   send in1 init(ln1, ln2);
                                   send in2 init(in1, ln3);
                                   send in2 sum()
                            end"
       12)
      
      ;; modified oddeven example from page 329
      ;; mutual recursion of methods
      (oddeven-example-page329
       "let 
              oddeven = extend object
              method init() 1;
              method even(n) if zero?(n) then 1 else send self odd(-(n,1));
              method odd(n) if zero?(n) then 0 else send self even(-(n,1));
       in
              begin
                     send oddeven init();
                     list(send oddeven odd(13), send oddeven odd(14), 
                          send oddeven even(13), send oddeven even(14))
              end"
       (1 0 0 1))
      
      ;; figure 9.3 page 330 – example of inheritance 
      ;; modified to run with language
      (figure-9.3-inheritance
       "let
              point = extend object
              field x
              field y
              method init(initx, inity) begin set x = initx; set y = inity end;
              method move(dx, dy) begin set x = +(x,dx); set y = +(y,dy) end;
              method get-location() list(x,y);
       in
              let
                     colorpoint = extend point
                     field color
                     method set-color(c) set color = c;
                     method get-color() color;
              in
                     let 
                            p = clone point
                            cp = clone colorpoint
                     in
                            begin
                                   send p init(3,4);
                                   send cp init(10,20);
                                   send p move(3,4);
                                   send cp set-color(87);
                                   send cp move(10,20);
                                   list(send p get-location(), 
                                        send cp get-location(), 
                                        send cp get-color())
                            end"
       ((6 8) (20 40) 87))
      
      ;; figure 9.4 page 331 – field shadowing
      (figure-9.4-field-shadowing
       "let
              c1 = extend object
              field x
              field y
              method init() 1;
              method setx1(v) set x = v;
              method sety1(v) set y = v;
              method getx1() x;
              method gety1() y;
       in
              let
                     c2 = extend c1
                     field y
                     method sety2(v) set y = v;
                     method getx2() x;
                     method gety2() y;
              in 
                     let
                            o2 = clone c2
                     in
                            begin
                                   send o2 init();
                                   send o2 setx1(101);
                                   send o2 sety1(102);
                                   send o2 sety2(999);
                                   list(send o2 getx1(),
                                        send o2 gety1(),
                                        send o2 getx2(),
                                        send o2 gety2())
                            end"
       (101 102 101 999))
      
      ;; book example page 332 – dynamic dispatch again but this time involving self
      (dynamic-dispatch-example-page332
       "let 
              o1 = extend object 
              method m1 () 11; 
              method m2() send self m1(); 
       in 
              let 
                     o2 = extend o1 
                     method m1() 22; 
              in 
                     list(send o1 m1(), send o2 m1(), send o2 m2())"
       (11 22 22))
      
      ;; similar to above example:
      (dynamic-dispatch-another-example
       "let c = extend object method k() 10;
in
let c0 = extend c method m() send self k();
in
let c2 = extend c0 method k() 11;
in
begin
send c2 m()
end"
       11)
      
      ;; figure 9.5 page 333 – not using super
      ;; inheritance
      (figure-9.5-not-using-super
       "let
              point = extend object
              field x
              field y
              method init(initx, inity) begin set x = initx; set y = inity end;
              method move(dx, dy) begin set x = +(x,dx); set y = +(y,dy) end;
              method get-location() list(x,y);
       in
              let
                     colorpoint = extend point
                     field color
                     method init(initx, inity, initcolor) 
                            begin 
                                   set x = initx; 
                                   set y = inity; 
                                   set color = initcolor
                            end;
                     method set-color(c) set color = c;
                     method get-color() color;
              in
                     let 
                            cp = clone colorpoint
                     in
                            begin
                                   send cp init(3,4,172);
                                   list(send cp get-location(), 
                                        send cp get-color())
                            end"
       ((3 4) 172))
      
      ;; figure 9.5 page 333 – modified to use super
      ;; inheritance and using super to set fields/call methods
      (figure-9.5-using-super
       "let
              point = extend object
              field x
              field y
              method init(initx, inity) begin set x = initx; set y = inity end;
              method move(dx, dy) begin set x = +(x,dx); set y = +(y,dy) end;
              method get-location() list(x,y);
       in
              let
                     colorpoint = extend point
                     field color
                     method init(initx, inity, initcolor) 
                            begin 
                                   super init(initx, inity);
                                   set color = initcolor
                            end;
                     method set-color(c) set color = c;
                     method get-color() color;
              in
                     let 
                            cp = clone colorpoint
                     in
                            begin
                                   send cp init(3,4,172);
                                   list(send cp get-location(), 
                                        send cp get-color())
                            end"
       ((3 4) 172))
      
      ;; another example of using the super keyword with extended objects
      (super-another-example
       "
let c = extend object method k() 10;
in
let c0 = extend c method m() super k();
in
let c2 = extend c0 method k() 11;
in
begin
send c2 m()
end"
       10)
      
      ;; figure 9.6 page 334 – interaction of super and self
      (figure-9.6-interaction-of-super-and-self
       "let
              c1 = extend object
              method init() 1;
              method m1() send self m2();
              method m2() 13;
       in
              let
                     c2 = extend c1
                     method m1() 22;
                     method m2() 23;
                     method m3() super m1();
              in
                     let
                            c3 = extend c2
                            method m1() 32;
                            method m2() 33;
                     in 
                            let 
                                   o3 = clone c3
                            in
                                   begin
                                          send o3 init();
                                          send o3 m3()
                                   end"
       33)
      
      ;; example of an extend operation demonstrating that an extend preserves access to parent references
      (extend-example 
       "let 
              c = extend object 
              field x 
              method setx(arg) set x = arg; 
              method getx() x;
        in
              let 
                     c0 = extend c 
                     method setx(arg) set x = arg; 
                     method getx() super getx();
              in
                     let 
                            c1 = extend c0
                     in
                            begin
                                   send c0 setx(1);
                                   send c1 setx(5);
                                   send c0 getx()
                            end"
       5)
      
      ;; visibility of variables
      (visibility-of-declared-variables
       "let x = 10
in
let c1 = extend object field y method m(a) +(x,a);
in send c1 m(4)"
       14)
      ;; example showing dynamic binding used (method calling)
      (dynamic-binding-for-methods
       "let x = 10
in 
let c1 = extend object method m(a) +(a,x);
in 
let x = 15
in send c1 m(5)"
       20)
      
      ;; another (crazy) dynamic binding example
      (dynamic-binding-for-procs-in-methods
       "let x = 10
in let c1 = extend object method m(a) proc(b) +(+(a,x),b);
in let x = 15
in (send c1 m(5) 7)"
       27)
      
      ;; another (crazier) dynamic binding example
      (dynamic-binding-for-procs-in-methods-again-but-crazier
       "let x = 10
in let c0 = extend object method m(a) +(x, a);
       c1 = extend object method m(a) proc(b) +(b, +(+(a,x), send c0 m(+(a,x))));
in let x = 15
in (send c1 m(5) -13)"
       42)
      ))
  )
