;;;;
;;;; Tables for routing
;;;;
(in-package #:systems.duck.waddle.routing)

(defclass routing-table ()
  ((tree :initarg :tree
         :accessor route-tree
         :documentation "A tree of regular route segments")
   (rooted :initarg :rooted
           :accessor rooted-route-tree
           :documentation "A tree of route segments starting from the app root")
   (absolute :initarg :absolute
             :accessor absolute-route-tree
             :documentation "A tree of route segments starting from the absolute root")
   (mount :initarg :mount
          :accessor route-mount
          :documentation "Where this table exists in the routing space"))
  (:default-initargs :tree nil :rooted nil :absolute nil :mount nil)
  (:documentation "A holder of route segments"))

(defmethod print-object ((rt routing-table) stream)
  (print-unreadable-object (rt stream :type t :identity t)
    (format stream "~%Relative tree: ~s~%---~%~@[Rooted tree: ~s~%---~%~]~@[Absolute tree: ~s~%---~%~]"
            (route-tree rt) (rooted-route-tree rt) (absolute-route-tree rt))))

#|
Each level of a routing tree is a list of heads.

A head is a cons; the CAR is the segment to match, the CDR is a list of sub-heads

A head with a CAR of NIL is a terminal, and the CDR is an action.

Example:
"you/me/are"       --> 'test
"you/me/eri"       --> 'xxx
"you/me/eri/quack" --> 'zzz

(list
  (cons "you"
    (list
      (cons "me"
        (list
          (cons "are"
            (list
              (cons NIL 'TEST)))
          (cons "eri"
            (list
              (cons NIL 'XXX)
              (cons "quack"
                (list
                  (cons NIL 'ZZZ))))))))))

We could simplify and combine segments with no options,
but we don't to keep the initial implementation simple.
|#

(defgeneric route (table route)
  (:documentation "Gets the action for ROUTE in TABLE, and any route parameters as second value"))

(defgeneric (setf route) (action table route)
  (:documentation "Adds ROUTE to TABLE that points to ACTION"))

(defun parse-segment (str &optional first)
  "Parses a string segment STR into a routing segment. If FIRST, checks for absolute/root routes."
  (cond
    ((and first (string= "" str)) 'absolute)
    ((and first (string= "~" str)) 'root)
    ((str:starts-with? ":" str) (intern (str:upcase (str:s-rest str)) :keyword))
    (t str)))

(defmethod (setf route) (action (table routing-table) (route string))
  "Parses a string ROUTE and adds it to TABLE"
  (loop for segment in (str:split "/" route)
        for first = t then nil
        collecting (parse-segment segment first) into parsed-list
        finally (return (setf (route table parsed-list) action))))

(defun merge-route (action tree route)
  "Creates a merged routing tree, from TREE, with ROUTE, pointing to ACTION.
TREE is either a list (existing routes), or nil (needs constructed anew).
"
  (if (and (null tree) (null route))
      (cons (cons nil action) nil)
      (let ((head (find (first route) tree :key #'car :test #'equal)))
        (if (null head)
            (cons (cons (first route) (merge-route action nil (rest route))) tree)
            (progn
              (if (null (car head))
                  (rplacd head action)
                  (rplacd head (merge-route action (cdr head) (rest route))))
              tree)))))

(defmethod (setf route) (action (table routing-table) (route list))
  "Adds a list of segments ROUTE to TABLE pointing to ACTION"
  (cond
    ((eql (first route) 'absolute)
     (setf (absolute-route-tree table)
           (merge-route action (absolute-route-tree table) (rest route))))
    ((eql (first route) 'root)
     (setf (rooted-route-tree table)
           (merge-route action (rooted-route-tree table) (rest route))))
    (t
     (setf (route-tree table)
           (merge-route action (route-tree table) route))))
  action)

(defmethod route ((table routing-table) (route string))
  "Gets a route action"
  (let ((segments (str:split "/" route)))
    (cond
      ((string= "" (first segments))
       (setf (first segments) 'absolute))
      ((string= "~" (first segments))
       (setf (first segments) 'root)))
    (route table segments)))

(defun follow-route (tree route &optional params)
  (loop for head in tree
        for seg = (car head)
        when (and (stringp seg) (string= seg (car route)))
          do (return (follow-route (cdr head) (cdr route) params))
        when (and (keywordp seg) (not (null route)))
          do (return (follow-route (cdr head) (cdr route) (cons (cons seg (car route)) params)))
        when (and (null seg) (null route))
          do (return (values (cdr head) params))
        finally (return (values nil nil))))

(defmethod route ((table routing-table) (route list))
  "Gets a route action"
  ;; TODO: figure out routing table mounting and stuff
  ;;(let* ((mount-mismatch (mismatch (route-mount table) route :test #'equal))
  ;;       (not-mount
  (follow-route (route-tree table) route))
