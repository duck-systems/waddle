;;;;
;;;; Apps - a grouper for controllers
;;;;
(in-package #:systems.duck.waddle)

(defclass app (ningle:app route-options-mixin)
  ((controllers :reader controllers
                :initarg :controllers
                :type hash-table
                :documentation "The set of controllers in this app"))
  (:default-initargs :site-root ""
                     :controllers (make-hash-table))
  (:documentation "A waddle app"))

(defvar *app* (make-instance 'app) "The app")
