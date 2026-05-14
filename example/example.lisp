;;;;
;;;; An example Waddle app
;;;;
(defpackage #:systems.duck.waddle.example
  (:use #:cl)
  (:local-nicknames (#:waddle #:systems.duck.waddle))
  (:export #:start))

(in-package #:systems.duck.waddle.example)

(waddle:define-action "/hello-world" :get () ()
  "A basic action that returns just text"
  "Hello, world!")

(defun start ()
  (clack:clackup waddle:*app* :port 8080 :address "0.0.0.0"))


(waddle:define-action hello-world (controller)
  (:method :GET)
  (:route "") ;; default: hello-world
  (:bind xxx)
  (:post (&from-body x &from-query y)
         (declare (type my-model-type x))
         body)
  (:on (model-bind-error mbe)
       xxx))

(defgeneric bind-model (type content)
  ;; dispatch on body? JSONBODY vs FORMBODY vs WHATEVER?
  ;; But no, because we might be binding query params or route segment
  (:method ((f function) content)
    "Default function binding by calling it"
    (funcall f content))
  (:documentation "Binds a model to a piece of content"))

(waddle:define-controller common-actions-controller ()
  (:route "common/:slug")
  (:bind (slug (m:find-by-slug nil slug)))
  (:on (model-bind-failure xxx)
       (return not-found or something)))
