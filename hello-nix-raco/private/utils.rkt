#lang racket/base

(require threading)

(provide transform-list)

;; Demonstrates threading macros from the threading-lib dependency.
;; Filters to positive numbers, doubles them, and sorts.
(define (transform-list items)
  (~>> items (filter number?) (filter positive?) (map (lambda (x) (* x 2))) (sort _ <)))

(module+ test
  (require rackunit)
  (check-equal? (transform-list '(3 -1 "hello" 2 0 5)) '(4 6 10))
  (check-equal? (transform-list '()) '()))
