#lang info

(define collection "hello-nix-raco")
(define version "0.1.0")
(define deps '("base" "threading-lib" "pprint-compact"))
(define build-deps '("rackunit-lib" "fmt" "review" "resyntax"))
(define scribblings '())
(define pkg-desc "Proof of concept: Racket package built with Nix")
(define pkg-authors '(bkc))
(define pre-install-collection "private/install-hello-native.rkt")
