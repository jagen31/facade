#lang racket/base

;; Art is interpreted while compiling, so the names in it are looked up by
;; facade rather than by the expander, and Check Syntax never sees them used.
;; Tell it, the way a macro that consumes identifiers does.

(require (for-template racket/base))
(provide record-art-uses!)

(define intro (make-interned-syntax-introducer 'facade/af))

;; art-name? : identifier -> any, true for a name bound as an art form
(define (record-art-uses! stx art-name?)
  (define ids
    (let loop ([s stx] [acc '()])
      (cond
        [(identifier? s) (if (art-name? s) (cons (syntax-property (intro s 'add) 'original-for-check-syntax #t) acc) acc)]
        [(syntax? s) (loop (syntax-e s) acc)]
        [(pair? s) (loop (cdr s) (loop (car s) acc))]
        [else acc])))
  (unless (null? ids)
    ;; not in a module (at the REPL, say), there is nowhere to put it
    (with-handlers ([exn:fail? void])
      (syntax-local-lift-module-end-declaration
       (syntax-property (quote-syntax (define-values () (values))) 'disappeared-use ids)))))
