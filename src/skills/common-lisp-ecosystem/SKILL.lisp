(skill "common-lisp-ecosystem"
  :description "Use for Common Lisp, SBCL, Coalton, or ASDF code, and when running, debugging, profiling, or stopping a stuck SBCL."
  :frontmatter (("metadata" (("version" "5.0.0"))))
  (section "Running SBCL"
    "Run checks in a fresh process with `sbcl --non-interactive --eval '(require :asdf)' --load <file>`; each option is read separately, so forms that name ASDF go after `(require :asdf)`. With `--script <file>`, a following `--eval` is a script argument, not an option. Exit status zero does not prove a test ran: require a nonzero test count. Load Quicklisp's setup before the reader sees a `ql:` symbol, in an earlier form or option.")
  (section "ASDF and packages"
    "A warm image may have the system registered from another checkout: check `asdf:system-source-file` before trusting a load, test, or benchmark, and remember a cached FASL may live outside the workspace. Load an explicit definition with `asdf:load-asd`, then `asdf:load-system`, and resolve fixtures with `asdf:system-relative-pathname`. A library bootstrap must not replace its caller's source registry. Name a test system in the primary definition file after the primary system followed by `/`, as in `project/test`, and check that `asdf:test-op` runs the project's runner and signals on a failed assertion. `:export` interns a symbol without defining anything; check documented exports with `fboundp`.")
  (section "Boundaries"
    "Enforce construction invariants in `initialize-instance :after` when callers can instantiate an exported class directly. Pass untrusted text as a format argument, as in `(error \"~A\" message)`. `digit-char-p` accepts non-ASCII digits, so check ASCII grammars with explicit ranges.")
  (section "Concurrency and profiling"
    "A timed `sb-thread:condition-wait` can return false without the mutex; on that return, unwind without touching the state it protects. `sb-profile` is a package, not a module: call `sb-profile:profile`, `report`, and `unprofile` without `require`.")
  (section "Coalton"
    "Within `coalton-toplevel`, `declare` gives a signature and `define` the implementation. A `lisp` bridge trusts its declared result type."
    (code-block :language "lisp" "(coalton-toplevel
  (declare random-int (Integer -> Integer))
  (define (random-int n)
    (lisp Integer (n)
      (cl:random n))))")
    "For concurrent builds, read-time evaluation, reloads, mutable keys, or file publication, read "
    (link (:reference "common-lisp-ecosystem/asdf-and-source-reliability") "ASDF and source reliability")
    ". For hangs, process cleanup, callbacks, or statistical profiling, read "
    (link (:reference "common-lisp-ecosystem/sbcl-operations") "SBCL operations")
    "."))
