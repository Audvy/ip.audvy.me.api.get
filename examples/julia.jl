# ] add HTTP JSON3
using HTTP, JSON3

response = HTTP.get("https://ip.audvy.me/api/json"; readtimeout = 10)
info = JSON3.read(response.body)

orunknown(x) = x === nothing ? "unknown" : x

println("IP:       ", info.ip, " (IPv", info.ipVersion, ")")
println("Location: ", orunknown(info.location.city), ", ", orunknown(info.location.country))
println("ISP:      ", orunknown(info.network.isp))
