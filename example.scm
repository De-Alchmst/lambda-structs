(module example ()
  (import scheme (chicken base)
          (chicken syntax)
          lambda-structs)

  (define-struct person (name age))
  (define p1 (person "Alice" 30))
  (define p2 (p1 'clone-set-name "Bob"))
  (p1 'set-age! 31)

  ;; line as the compiler will probably complain about p2's type being undefined
  (print "--------------------------------------------------------")
  (print (p1 'name) " " (p1 'age))
  (print (p2 'name) " " (p2 'age)))
