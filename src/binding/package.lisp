;;;;
;;;; Model binding package
;;;;
(defpackage #:systems.duck.waddle.binding
  (:use #:cl)
  ;; Main binding protocol
  (:export #:bind-model #:bind-model-class #:bind-model-instance)
  ;; Binding specs
  (:export #:binding-spec #:binding-key)
  ;; Binding conditions
  (:export #:binding-condition #:binding-error
           #:binding-not-found #:binding-invalid)
  (:documentation "A package for model binding."))
