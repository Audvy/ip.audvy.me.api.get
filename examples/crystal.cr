require "http/client"
require "json"

struct Location
  include JSON::Serializable
  getter city : String?
  getter region : String?
  getter country : String?
end

struct Network
  include JSON::Serializable
  getter asn : Int64?
  getter isp : String?
end

struct IpInfo
  include JSON::Serializable
  getter ip : String
  @[JSON::Field(key: "ipVersion")]
  getter ip_version : Int32
  getter location : Location
  getter network : Network
end

response = HTTP::Client.get("https://ip.audvy.me/api/json")
raise "HTTP #{response.status_code}" unless response.success?
info = IpInfo.from_json(response.body)

puts "IP:       #{info.ip} (IPv#{info.ip_version})"
puts "Location: #{info.location.city || "unknown"}, #{info.location.country || "unknown"}"
puts "ISP:      #{info.network.isp || "unknown"}"
