#lang racket/base

(require threading
         "private/format.rkt"
         "private/hello-native.rkt"
         "private/hello-rust-native.rkt"
         "private/utils.rkt")

(provide greet
         hello-print-hello
         hello-rust-hardy-ramanujan
         pipeline-demo
         format-greeting)

(define (greet name)
  (format "Hello, ~a! (from nix-built racket)" name))

(define (pipeline-demo items)
  (~>> items (filter positive?) (map add1) (foldl + 0)))

(define (format-greeting name)
  (pretty-items (list (greet name)
                      (format "C++ native result: ~a" (hello-print-hello))
                      (format "Rust native result: ~a" (hello-rust-hardy-ramanujan))
                      (format "Pipeline: ~a" (pipeline-demo '(-1 0 1 2 3)))
                      (format "Transformed: ~a" (transform-list '(5 -3 "skip" 2 -1 4))))))

(module+ main
  (displayln (format-greeting "World")))

(module+ test
  (require rackunit)
  (check-equal? (greet "Test") "Hello, Test! (from nix-built racket)")
  (check-equal? (hello-print-hello) 42)
  (check-equal? (hello-rust-hardy-ramanujan) 1729)
  (check-equal? (pipeline-demo '(-1 0 1 2 3)) 9)
  (check-equal? (pipeline-demo '()) 0)
  (check-equal? (pipeline-demo '(-5 -3)) 0))
