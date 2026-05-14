;;;;
;;;; Binding conditions
;;;;
(in-package #:systems.duck.waddle.binding)

(define-condition binding-condition ()
  ()
  (:documentation "The parent of all binding conditions"))

(define-condition binding-error (binding-condition error)
  ()
  (:documentation "A binding error"))

(define-condition binding-not-found (binding-error)
  ()
  (:documentation "Signaled when binding fails because the requested object is not found."))

(define-condition binding-invalid (binding-error)
  ()
  (:documentation "Signaled when binding fails due to invalid content being bound"))
