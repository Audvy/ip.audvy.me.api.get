;; deps.edn: {:deps {clj-http/clj-http {:mvn/version "3.13.0"}
;;                   cheshire/cheshire {:mvn/version "5.13.0"}}}
(ns ip-info.core
  (:require [clj-http.client :as http]))

(defn -main []
  (let [{:keys [ip ipVersion location network]}
        (:body (http/get "https://ip.audvy.me/api/json"
                         {:as :json                ; parsed with Cheshire, keys become keywords
                          :socket-timeout 10000
                          :connection-timeout 10000}))]
    (println (str "IP:       " ip " (IPv" ipVersion ")"))
    (println (str "Location: " (or (:city location) "unknown") ", " (or (:country location) "unknown")))
    (println (str "ISP:      " (or (:isp network) "unknown")))))
