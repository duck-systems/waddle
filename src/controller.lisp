;;;;
;;;; Controllers - for grouping actions
;;;;
(in-package #:systems.duck.waddle)

(defclass controller (route-options-mixin)
  ((actions :reader actions
            :initarg :actions
            :type hash-table
            :documentation "Set of actions associated with this controller"))
  (:default-initargs :actions (make-hash-table))
  (:documentation "A grouper for actions"))

(defun find-controller (name)
  "Looks up a controller from the symbol NAME"
  (etypecase name
    (controller name)
    (symbol (get name 'controller))
    (null nil)))

(defun add-action (controller action)
  "Adds ACTION to CONTROLLER. Returns the previous action (if any) with the same name"
  (let* ((name (name action))
         (old-action (gethash name (actions controller))))
    (setf (gethash name (actions controller)) action)
    old-action))
