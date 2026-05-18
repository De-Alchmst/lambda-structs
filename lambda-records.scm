; MIT License

; Copyright (c) 2026 De-Alchmst

; Permission is hereby granted, free of charge, to any person obtaining a copy
; of this software and associated documentation files (the "Software"), to deal
; in the Software without restriction, including without limitation the rights
; to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
; copies of the Software, and to permit persons to whom the Software is
; furnished to do so, subject to the following conditions:

; The above copyright notice and this permission notice shall be included in all
; copies or substantial portions of the Software.

; THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
; IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
; FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
; AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
; LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
; OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
; SOFTWARE.

(module lambda-records (define-record)
  (import scheme (chicken base)
          (chicken syntax))


  (define-syntax define-record
    (er-macro-transformer
      (lambda (exp rename compare)
        (let [(name  (cadr exp))
              (args  (caddr exp))
              (larg  (rename 'larg))
              (lrest (rename 'lrest))
              (ltmp  (rename 'tmp))]

          (list (rename 'define) (cons name args)
               (list (rename 'lambda) (cons larg lrest)
                     (cons (rename 'cond)
                       (foldl
                         (lambda (acc lst)
                           (foldr cons acc lst))
                        
                         '()

                         (map ;; args
                           (lambda (arg)
                             (list

                               ;; get
                               (list
                                 (list (rename 'equal?) larg (list (rename 'quote) arg))
                                 arg)

                               ;; set!
                               (list
                                 (list (rename 'equal?) larg
                                       (list (rename 'quote)
                                             (string->symbol
                                               (string-append
                                                 "set-" (symbol->string arg) "!")))) 

                                 (list (rename 'set!) arg (list (rename 'car) lrest)))

                               ;; clone-set
                               (list
                                 (list (rename 'equal?) larg
                                       (list (rename 'quote)
                                             (string->symbol
                                               (string-append
                                                 "clone-set-" (symbol->string arg))))) 

                                 (list (rename 'let)
                                       (list (list ltmp (cons name args)))
                                       (list ltmp 
                                             (list (rename 'quote)
                                               (string->symbol
                                                 (string-append "set-" (symbol->string arg) "!")))
                                             (list (rename 'car) lrest))
                                       ltmp))))
                           args))))))))))
