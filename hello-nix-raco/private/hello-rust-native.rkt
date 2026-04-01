#lang racket/base

(require racket/contract
         "ffi-rust-raw.rkt")

(provide
 (contract-out
  [hello-rust-hardy-ramanujan (-> exact-integer?)]))

(define (hello-rust-hardy-ramanujan)
  (hello-rust-hardy-ramanujan/raw))

(module+ test
  (require rackunit)
  (check-equal? (hello-rust-hardy-ramanujan) 1729)
  (check-pred exact-integer? (hello-rust-hardy-ramanujan)))
