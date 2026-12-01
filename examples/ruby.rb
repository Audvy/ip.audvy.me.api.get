require "net/http"
require "json"

uri = URI("https://ip.audvy.me/api/json")
response = Net::HTTP.get_response(uri)
raise "HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)

info = JSON.parse(response.body, symbolize_names: true)
location = info[:location]

puts "IP:       #{info[:ip]} (IPv#{info[:ipVersion]})"
puts "Location: #{location[:city] || 'unknown'}, #{location[:country] || 'unknown'}"
puts "ISP:      #{info.dig(:network, :isp) || 'unknown'}"
