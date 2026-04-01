#lang racket/base

(require ffi/unsafe
         ffi/unsafe/define
         racket/runtime-path)

(provide hello-print-hello/raw)

(define-runtime-path native-libs-dir "../native-libs")

(define-ffi-definer define-hello
  (ffi-lib (build-path native-libs-dir "libhello_shared")))

(define-hello hello-print-hello/raw
  (_fun -> _int)
  #:c-id hello_print_hello)

(module+ test
  (require rackunit)
  (check-equal? (hello-print-hello/raw) 42))
