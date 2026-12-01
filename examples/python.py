import requests

response = requests.get("https://ip.audvy.me/api/json", timeout=10)
response.raise_for_status()
info = response.json()

location = info["location"]
print(f"IP:       {info['ip']} (IPv{info['ipVersion']})")
print(f"Location: {location['city'] or 'unknown'}, {location['country'] or 'unknown'}")
print(f"ISP:      {info['network']['isp'] or 'unknown'}")
