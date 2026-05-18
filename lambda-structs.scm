; MIT License
;
; Copyright (c) 2026 De-Alchmst
;
; Permission is hereby granted, free of charge, to any person obtaining a copy
; of this software and associated documentation files (the "Software"), to deal
; in the Software without restriction, including without limitation the rights
; to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
; copies of the Software, and to permit persons to whom the Software is
; furnished to do so, subject to the following conditions:
;
; The above copyright notice and this permission notice shall be included in all
; copies or substantial portions of the Software.
;
; THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
; IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
; FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
; AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
; LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
; OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
; SOFTWARE.

(module lambda-structs (define-struct)
  (import scheme (chicken base)
          (chicken syntax))


  ;; defines a struct constructor
  ;; usage:
  ;; ; define constructor
  ;; (define-struct <name> (<field1> <field2> ...))
  ;; ; create an instance
  ;; (<name> <value1> <value2> ...)
  ;; ; read from a field
  ;; (<instance> '<field>)
  ;; ; write to a field mutably
  ;; (<instance> 'set-<field>! <value>)
  ;; ; write to a field immutably (clone and set)
  ;; (<instance> 'clone-set-<field> <value>)
  (define-syntax define-struct
    (er-macro-transformer
      (lambda (exp rename compare)
        (let [(name  (cadr exp))
              (args  (caddr exp))
              (larg  (rename 'larg))  ; lambda args
              (lrest (rename 'lrest)) ; lambda rest
              (ltemp (rename 'tmp))]  ; lambda temp

          ;; deine `name` as a function returning a lambda
          ;; args of the function act as fields of the struct, and the lambda
          ;; operates on them based on a `cond` expression expecting symbols
          ;; generated from the function's argument names
          (list (rename 'define) (cons name args)
            ;; (lambda (larg . lrest)` -> variadic lambda
            (list (rename 'lambda) (cons larg lrest)

              ;; if larg not provided, make it's `car` null
              (list (rename 'when) (list (rename 'null?) lrest)
                    (list (rename 'set!) lrest (list (rename 'quote) '(()))))

              ;; this constructs a `cond` expression, to generate all needed
              ;; clauses in a single `map`, each iteration returns a list of
              ;; clauses, which are then flattened into a single clause list
              (cons (rename 'cond)
                (foldl
                  (lambda (acc lst)
                    (foldr cons acc lst))
                 
                  '()

                  (map ;; args
                    (lambda (arg)
                      (list

                        ;; GET
                        ;; just return the coresponding arg
                        (list
                          (list (rename 'equal?) larg (list (rename 'quote) arg))
                          arg)

                        ;; SET!
                        ;; match against `set-<arg>!`
                        ;; set the coresponding arg to the value of `car lrest`
                        (list
                          (list (rename 'equal?) larg
                                (list (rename 'quote)
                                      (string->symbol
                                        (string-append
                                          "set-" (symbol->string arg) "!")))) 

                          (list (rename 'set!) arg (list (rename 'car) lrest)))

                        ;; CLONE-SET
                        ;; match against `clone-set-<arg>`
                        ;; create a new struct with current values and then
                        ;; call `set-<arg>!` on it with the value of `car lrest`
                        (list
                          (list (rename 'equal?) larg
                                (list (rename 'quote)
                                      (string->symbol
                                        (string-append
                                          "clone-set-" (symbol->string arg))))) 

                          ;; new struct is stored in a temporary variable `ltemp`
                          (list (rename 'let)
                                (list (list ltemp (cons name args)))

                                (list ltemp 
                                      (list (rename 'quote)
                                        (string->symbol
                                          (string-append
                                            "set-" (symbol->string arg) "!")))
                                      (list (rename 'car) lrest))

                                ltemp))))
                    args))))))))))
