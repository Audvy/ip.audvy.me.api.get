#lang racket/base
(require net/url json)

(define info
  (call/input-url (string->url "https://ip.audvy.me/api/json") get-pure-port read-json))

(define (text table key)
  (define value (hash-ref table key 'null))
  (if (string? value) value "unknown"))

(define location (hash-ref info 'location))
(printf "IP:       ~a (IPv~a)\n" (hash-ref info 'ip) (hash-ref info 'ipVersion))
(printf "Location: ~a, ~a\n" (text location 'city) (text location 'country))
(printf "ISP:      ~a\n" (text (hash-ref info 'network) 'isp))
