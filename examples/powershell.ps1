# Invoke-RestMethod parses the JSON response into objects automatically
$info = Invoke-RestMethod -Uri 'https://ip.audvy.me/api/json' -TimeoutSec 10

$city    = $info.location.city    ?? 'unknown'   # ?? needs PowerShell 7+
$country = $info.location.country ?? 'unknown'

"IP:       $($info.ip) (IPv$($info.ipVersion))"
"Location: $city, $country"
"ISP:      $($info.network.isp ?? 'unknown')"
