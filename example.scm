(module example ()
  (import scheme (chicken base)
          lambda-records)

  (define-record person (name age))
  (define p1 (person "Alice" 30))
  (print (p1 'name) (p1 'age)))
