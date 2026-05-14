;;;;
;;;; Actions
;;;;
(in-package #:systems.duck.waddle)

(defclass action (route-options-mixin)
  ((name :reader name
         :initarg :name
         :type (or symbol null)
         :documentation "This action's name"))
  (:documentation "A web action"))

(defun register-action (name controller method route)
  "Registers an action with the system"
  (let ((action (make-instance 'action
                               :name name
                               :parent-route-options controller)))
    (add-action controller action)))

(defgeneric process-action-output (app controller action request response body-fn)
  (:documentation "Calls BODY-FN and creates an output response")
  (:method (app controller action request response body-fn)
    "Base action output method. Invokes BODY-FN"
    (funcall body-fn)))

(defun build-action-callback2 (arg-options params-vars body-fn)
  "Builds an action callback.

BODY-FN should be a function taking at least four parameters
(json, query, body-params, session), followed by parameters in the params list. The first four
params will be passed as NIL, unless the corresponding option is set in ARG-OPTIONS."
  (let ((params-kws (map 'list #'(lambda (v) (intern (symbol-name v) :keyword)) params-vars))
        (want-json (member :json arg-options))
        (want-query (member :query arg-options))
        (want-body-params (member :body-params arg-options))
        (want-session (member :session arg-options)))
    #'(lambda (params)
        (let ((params-list (map 'list #'(lambda (kw) (a:assoc-value params kw)) params-kws)))
          (apply body-fn
                 (when want-json (parse-json-from-body))
                 (when want-query (parse-query-params))
                 (when want-body-params (parse-body-params))
                 (when want-session (get-session))
                 params-list)))))

(defun build-action-callback ()
  (let ((params-var (gensym)))
    `#'(lambda (,params-var)
         ,@(when (null params) `((declare (ignore ,params-var))))
         (let ,(loop for p in params
                     collecting `(,p (cdr
                                      (assoc
                                       ,(intern (symbol-name p) :keyword)
                                       ,params-var))))
           (flet ((body-fn ()
                    (block ,block
                      (let (,@(when json `((,json (parse-json-from-body))))
                            ,@(when query `((,query (parse-query-params))))
                            ,@(when body-params `((,body-params (parse-body-params))))
                            ,@(when session `((,session (get-session)))))
                        ,@body))))
             (process-action-output *app*
                                    ,controller-var
                                    ,name
                                    ningle:*request*
                                    ningle:*response*
                                    #'body-fn))))))

(defmacro define-action2 (name method route (&rest options &key block &allow-other-keys)
                          params &body body)
  "Defines an action (mark II)"
  (let ((ningle-options (a:remove-from-plist options :json :query :block :body-params :session
                                                           :name :controller))
        (arg-options nil)
        (arg-params nil)
        (to-ignore nil))
    ;; Set up the argument option parameters
    (loop for p in '(:json :query :body-params :session)
          for v = (getf options p)
          if v do
            (push p arg-options)
            (push v arg-params)
          else do
            (let ((v (gensym)))
              (push v arg-params)
              (push v to-ignore)))
    (a:nreversef arg-params)
    (a:nreversef to-ignore)

    `(flet ((body-fn (,@arg-params ,@params)
              (declare (ignore ,@to-ignore))
              (block ,block ,@body)))
       (build-action-callback2 (list ,@arg-options) ',params #'body-fn))))

(defmacro define-action (route method
                         (&rest options
                          &key json query block body-params session name controller
                          &allow-other-keys)
                         params
                         &body body)
  "Defines an action"
  (let ((ningle-options (a:remove-from-plist options :json :query :block :body-params :session
                                                           :name :controller))
        (params-var (gensym))
        (controller-var (gensym)))
    `(let ((,controller-var (find-controller ,controller)))
       (setf (ningle:route *app* ,route :method ,method ,@ningle-options)
             ))))
