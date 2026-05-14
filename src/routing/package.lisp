;;;;
;;;; Routing functionality
;;;;
(defpackage #:systems.duck.waddle.routing
  (:use #:cl)
  (:local-nicknames (#:? #:trivia))
  (:export #:routing-table
           #:build-routing-table
           #:add-route))
