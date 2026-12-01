-- luarocks install luasec dkjson
local https = require("ssl.https")
local json = require("dkjson")

local body, status = https.request("https://ip.audvy.me/api/json")
assert(body and status == 200, "Request failed: " .. tostring(status))

local info, _, err = json.decode(body)
assert(info, err)

print("IP:       " .. info.ip .. " (IPv" .. info.ipVersion .. ")")
print("Location: " .. (info.location.city or "unknown") .. ", " .. (info.location.country or "unknown"))
print("ISP:      " .. (info.network.isp or "unknown"))
