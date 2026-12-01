# Compile with SSL support: nim c -d:ssl -r ip.nim
import std/[httpclient, json]

proc main() =
  let client = newHttpClient(timeout = 10_000)
  defer: client.close()

  let info = parseJson(client.getContent("https://ip.audvy.me/api/json"))
  let location = info["location"]

  echo "IP:       ", info["ip"].getStr, " (IPv", info["ipVersion"].getInt, ")"
  echo "Location: ", location{"city"}.getStr("unknown"), ", ", location{"country"}.getStr("unknown")
  echo "ISP:      ", info["network"]{"isp"}.getStr("unknown")

main()
