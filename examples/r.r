# install.packages("httr2")
library(httr2)

info <- request("https://ip.audvy.me/api/json") |>
  req_timeout(10) |>
  req_perform() |>
  resp_body_json()

or_unknown <- function(x) if (is.null(x)) "unknown" else x

cat(sprintf("IP:       %s (IPv%d)\n", info$ip, info$ipVersion))
cat(sprintf("Location: %s, %s\n", or_unknown(info$location$city), or_unknown(info$location$country)))
cat(sprintf("ISP:      %s\n", or_unknown(info$network$isp)))
