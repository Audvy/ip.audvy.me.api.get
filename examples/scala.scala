//> using scala 3
//> using dep com.softwaremill.sttp.client4::core:4.0.0
//> using dep com.lihaoyi::ujson:4.1.0
import sttp.client4.quick.*

@main def ipInfo(): Unit =
  val response = quickRequest.get(uri"https://ip.audvy.me/api/json").send()
  if !response.code.isSuccess then sys.error(s"HTTP ${response.code}")

  val info = ujson.read(response.body)
  val location = info("location")
  def text(value: ujson.Value) = value.strOpt.getOrElse("unknown")

  println(s"IP:       ${info("ip").str} (IPv${info("ipVersion").num.toInt})")
  println(s"Location: ${text(location("city"))}, ${text(location("country"))}")
  println(s"ISP:      ${text(info("network")("isp"))}")
