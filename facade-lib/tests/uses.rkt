#lang racket/base

;; Check Syntax learns of the art names a program uses

(require rackunit racket/list racket/runtime-path)

(define-runtime-path here ".")

(define program
  (string-append
   "#lang rhombus/and_meta\n"
   "import: \"../main.rhm\" open\n"
   "define_object note\n"
   "define_art motif:\n"
   "  note\n"
   "define_art piece:\n"
   "  motif\n"
   "  note c\n"         ; `c` names nothing
   "  at [interval 0 1]: note\n"))

(define (disappeared-uses stx)
  (let loop ([s stx])
    (cond
      [(syntax? s) (append (flatten (or (syntax-property s 'disappeared-use) '())) (loop (syntax-e s)))]
      [(pair? s) (append (loop (car s)) (loop (cdr s)))]
      [else '()])))

(define expanded
  (parameterize ([current-namespace (make-base-namespace)]
                 [current-load-relative-directory here]
                 [read-accept-reader #t])
    (define in (open-input-string program))
    (port-count-lines! in)
    (expand (read-syntax (build-path here "uses-test.rhm") in))))

(define used
  (for/list ([id (in-list (disappeared-uses expanded))] #:when (syntax-position id))
    (list (syntax-e id) (syntax-line id))))

(check-equal? (sort used string<? #:key (lambda (u) (format "~a ~a" (cadr u) (car u))))
              '((note 5) (motif 7) (note 8) (at 9) (interval 9) (note 9)))
