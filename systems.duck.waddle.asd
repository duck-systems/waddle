;;;;
;;;; Waddle System Definition
;;;;
(asdf:defsystem "systems.duck.waddle"
  :description "A web framework for Common Lisp"
  :depends-on ("alexandria"
               "flexi-streams"
               "lack"
               "ningle"
               "shasht"
               "str")
  :pathname "src"
  :components ((:file "package")
               (:module "routing"
                :serial t
                :components ((:file "package")
                             (:file "routing-table")))
               (:file "status-codes" :depends-on ("package"))
               (:file "request" :depends-on ("package"))
               (:file "response" :depends-on ("package"))
               (:file "routing0" :depends-on ("package"))
               (:file "app" :depends-on ("package" "routing0"))
               (:file "controller" :depends-on ("package" "routing0"))
               (:file "action" :depends-on ("package"
                                            "app"
                                            "controller"
                                            "request"
                                            "response"
                                            "routing0"))))

(asdf:defsystem "systems.duck.waddle/example"
  :description "An example of waddle"
  :depends-on ("systems.duck.waddle"
               "clack")
  :pathname "example"
  :components ((:file "example")))

(asdf:defsystem "systems.duck.waddle/binding"
  :description "A system for model binding"
  :pathname "src/binding"
  :components ((:file "package")
               (:file "condition" :depends-on ("package"))
               (:file "binding" :depends-on ("package"))))
