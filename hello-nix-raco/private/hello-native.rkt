#lang racket/base

(require racket/contract
         "ffi-raw.rkt")

(provide
 (contract-out
  [hello-print-hello (-> exact-integer?)]))

(define (hello-print-hello)
  (hello-print-hello/raw))

(module+ test
  (require rackunit)
  (check-equal? (hello-print-hello) 42)
  (check-pred exact-integer? (hello-print-hello)))
