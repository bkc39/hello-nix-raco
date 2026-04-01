#lang racket/base

(provide pre-installer)

(require racket/file)

(define (copy-native-libs! dest-dir source-dir pattern)
  (make-directory* dest-dir)
  (for ([f (in-list (directory-list source-dir))])
    (when (regexp-match? pattern (path->string f))
      (define src (build-path source-dir f))
      (define dst (build-path dest-dir f))
      (when (file-exists? dst)
        (delete-file dst))
      (copy-file src dst))))

(define (has-matching-files? dir pattern)
  (and (directory-exists? dir)
       (pair? (filter (lambda (f) (regexp-match? pattern (path->string f)))
                      (directory-list dir)))))

(define (pre-installer collections-top-path this-collection-path user-specific?)
  (define native-libs-dir (build-path this-collection-path "native-libs"))

  ;; C++ library
  (define cpp-lib-path (getenv "HELLO_NIX_NATIVE_LIB_PATH"))
  (cond
    [cpp-lib-path
     (copy-native-libs! native-libs-dir (build-path cpp-lib-path "lib")
                        #rx"^libhello_shared\\.")]
    [(has-matching-files? native-libs-dir #rx"^libhello_shared\\.")
     (void)]
    [else
     (error 'pre-installer
            "C++ library not found. Either:\n  1. Run: nix run .#copy-native-libs\n  2. Build manually and copy to ~a"
            (path->string native-libs-dir))])

  ;; Rust library
  (define rust-lib-path (getenv "HELLO_NIX_RUST_LIB_PATH"))
  (cond
    [rust-lib-path
     (copy-native-libs! native-libs-dir (build-path rust-lib-path "lib")
                        #rx"^libhello_rust\\.")]
    [(has-matching-files? native-libs-dir #rx"^libhello_rust\\.")
     (void)]
    [else
     (error 'pre-installer
            "Rust library not found. Either:\n  1. Run: nix run .#copy-native-libs\n  2. Build manually and copy to ~a"
            (path->string native-libs-dir))]))
