#lang racket/base

(require ffi/unsafe
         ffi/unsafe/define
         racket/runtime-path)

(provide hello-rust-hardy-ramanujan/raw)

(define-runtime-path native-libs-dir "../native-libs")

(define-ffi-definer define-hello-rust
  (ffi-lib (build-path native-libs-dir "libhello_rust")))

(define-hello-rust hello-rust-hardy-ramanujan/raw
  (_fun -> _int)
  #:c-id hello_rust_hardy_ramanujan)

(module+ test
  (require rackunit)
  (check-equal? (hello-rust-hardy-ramanujan/raw) 1729))
