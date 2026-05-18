(module lambda-records (define-record)
  (import scheme (chicken base)
          (chicken syntax))


  (define-syntax define-record
    (er-macro-transformer
      (lambda (exp rename compare)
        (let [(name (cadr exp))
              (args (caddr exp))
              (larg (rename 'larg))]

          (list (rename 'define) (cons name args)
               (list (rename 'lambda) (list larg)
                     (cons (rename 'cond)
                       (map ;; args
                        (lambda (arg)
                          (list
                            (list (rename 'equal?) larg (list (rename 'quote) arg))
                            arg))
                        args)))))))))
           

