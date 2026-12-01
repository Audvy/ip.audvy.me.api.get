;;; Uses Dexador (HTTP) and jzon (JSON) from Quicklisp
(ql:quickload '(:dexador :com.inuoe.jzon))

(let* ((info (com.inuoe.jzon:parse (dex:get "https://ip.audvy.me/api/json")))
       (location (gethash "location" info))
       (network (gethash "network" info)))
  (flet ((text (table key)
           (let ((value (gethash key table)))
             (if (stringp value) value "unknown"))))   ; JSON null parses as the symbol NULL
    (format t "IP:       ~a (IPv~a)~%" (gethash "ip" info) (gethash "ipVersion" info))
    (format t "Location: ~a, ~a~%" (text location "city") (text location "country"))
    (format t "ISP:      ~a~%" (text network "isp"))))
