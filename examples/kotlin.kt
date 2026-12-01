// Gradle: implementation("org.jetbrains.kotlinx:kotlinx-serialization-json:1.7.3")
// plus the plugin: kotlin("plugin.serialization")
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json
import java.net.URI
import java.net.http.HttpClient
import java.net.http.HttpRequest
import java.net.http.HttpResponse

@Serializable data class Location(val city: String? = null, val region: String? = null, val country: String? = null)
@Serializable data class Network(val asn: Long? = null, val isp: String? = null)
@Serializable data class IpInfo(val ip: String, val ipVersion: Int, val location: Location, val network: Network)

private val json = Json { ignoreUnknownKeys = true }

fun main() {
    val request = HttpRequest.newBuilder(URI.create("https://ip.audvy.me/api/json")).build()
    val response = HttpClient.newHttpClient().send(request, HttpResponse.BodyHandlers.ofString())
    check(response.statusCode() == 200) { "HTTP ${response.statusCode()}" }

    val info = json.decodeFromString(IpInfo.serializer(), response.body())
    println("IP:       ${info.ip} (IPv${info.ipVersion})")
    println("Location: ${info.location.city ?: "unknown"}, ${info.location.country ?: "unknown"}")
    println("ISP:      ${info.network.isp ?: "unknown"}")
}
