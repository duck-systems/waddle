;;;;
;;;; Model binding
;;;;
(in-package #:systems.duck.waddle.binding)

;;;
;;; Main protocol
;;;
(defgeneric bind-model (binding-spec content)
  (:documentation "Binds CONTENT as specified by BINDING-SPEC"))

(defgeneric bind-model-class (binding-spec class content)
  (:documentation "Binds CONTENT to a new instance of CLASS as specified by BINDING-SPEC"))

(defgeneric bind-model-instance (binding-spec instance content)
  (:documentation "Binds CONTENT to INSTANCE as specified by BINDING-SPEC"))

;;;
;;; Binding specifications
;;;
(defclass binding-spec ()
  ((key :initarg :key :reader binding-key))
  (:documentation "A binding specification."))

(defmethod bind-model ((spec binding-spec) content)
  "Default method that signals an error"
  (error "Unknown binding spec: ~a" spec))

;;;
;;; Default class binding
;;;
(defclass standard-class-binding-spec (binding-spec)
  ((class :initarg class :reader binding-class))
  ;; TODO: custom args for mapping names to slots?
  (:documentation "A binding specification for binding to a class"))

(defmethod bind-model ((spec standard-class-binding-spec) content)
  "Defers to BIND-MODEL-CLASS"
  (bind-model-class spec (binding-class spec) content))

(defmethod bind-model-class (spec (class standard-class) content)
  "Allocates an instance of CLASS and binds it to CONTENT"
  (let ((instance (allocate-instance class)))
    (bind-model-instance spec instance content)))

;;;
;;; Try to figure out a binding class...
;;;
;(defmethod
