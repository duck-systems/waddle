;;;;
;;;; Routing and routing options
;;;;
(in-package #:systems.duck.waddle)

(defclass route-options-mixin ()
  ((route-prefix :reader route-prefix
                 :initarg :route-prefix
                 :type string
                 :documentation "The route prefix for this component")
   (parent-route-options :reader parent-route-options
                         :initarg :parent-route-options
                         :type (or null route-options-mixin)
                         :documentation "The routing options parent for this component"))
  (:default-initargs :route-prefix ""
                     :parent-route-options nil)
  (:documentation "Mixin of routing options for components"))

(defgeneric build-routing-table (component)
  (:documentation "Builds a routing table for COMPONENT.
A routing table is a tree of route segments: strings (literals) and captures (variables).
Future: arbitrary (look-back) constraits, query parameters, segment parameters, etc.
A route is routable if, at the end of the tree branch, there is an action."))

(defun compute-route (component)
  "Computes a route (or route prefix) for COMPONENT.

If a component's route starts with '/', it is considered an absolute URI and no parent
components are added. If a route starts with '~/', only the upper-most parent's prefix is
prepended (i.e., the root application path from the APP component)."
  (declare (type route-options-mixin component))
  (flet ((join-routes (r1 r2)
           "Joins two routes with a '/' separator"
           (if (str:ends-with? "/" r1)
               (str:concat r1 r2)
               (str:concat r1 "/" r2))))
    (let ((prefix (route-prefix component)))
      (cond
        ;; Absolute path: just return the prefix
        ((str:starts-with? "/" prefix) prefix)
        ;; Root-relative path: traverse up to the top-level component and join
        ((str:starts-with? "~/" prefix)
         (if (null (parent-route-options component))
             prefix
             (let ((top-level (loop with start = component
                                    for parent = (parent-route-options start)
                                    until (null parent)
                                    finally (return start))))
               (join-routes (compute-route top-level) prefix))))
        ;; Relative path: join all parent components above this one
        (t
         (let* ((parent (parent-route-options component))
                (parent-prefix (if (null parent) "" (compute-route parent))))
           (join-routes parent-prefix prefix)))))))
