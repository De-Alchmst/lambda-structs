# Lambda-Structs

This is an example of structs (as `define-record` was already taken) implemented
using clojures.
It is written for [CHICKEN scheme](https://call-cc.org/)
(`csm -program example ; ./example` to run), but it should be easily ported to
other Schemes.

### Usage

```
; define constructor
(define-struct person (name age))

; create an instance
(define p1 (person "Alice" 37))

; read from a field
(p1 'name)

; write to a field mutably
(p1 'set-age! 37)

; write to a field immutably (clone and set)
(p1 'clone-set-name "Bob")
```

See [example.scm](./example.scm).

This could further be expanded to support methods, but they don't fit the LISP
philosophy and I would consider this example to be sufficient at demostrating
the idea.
Their implementation is therefor left as an exercise for the reader.
