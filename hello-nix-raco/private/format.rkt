#lang racket/base

(require pprint-compact)

(provide pretty-items)

;; Demonstrates usage of the pprint-compact dependency.
;; Formats a list of strings as a vertical bullet list.
(define (pretty-items items)
  (define doc
    (v-concat (for/list ([item (in-list items)])
                (text (format "* ~a" item)))))
  (pretty-format doc #:width 80))

(module+ test
  (require rackunit)
  (check-equal? (pretty-items '("one" "two" "three")) "* one\n* two\n* three"))
