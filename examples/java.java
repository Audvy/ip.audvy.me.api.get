// Java 17+ with Jackson (com.fasterxml.jackson.core:jackson-databind:2.18.2)
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.Objects;

public class Main {
    record Location(String city, String region, String country) {}
    record Network(Long asn, String isp) {}
    record IpInfo(String ip, int ipVersion, Location location, Network network) {}

    private static final ObjectMapper MAPPER = new ObjectMapper()
            .configure(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES, false);

    public static void main(String[] args) throws Exception {
        HttpClient client = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(10)).build();
        HttpRequest request = HttpRequest.newBuilder(URI.create("https://ip.audvy.me/api/json")).GET().build();
        HttpResponse<String> response = client.send(request, HttpResponse.BodyHandlers.ofString());
        if (response.statusCode() != 200) throw new IllegalStateException("HTTP " + response.statusCode());

        IpInfo info = MAPPER.readValue(response.body(), IpInfo.class);
        System.out.println("IP:       " + info.ip() + " (IPv" + info.ipVersion() + ")");
        System.out.println("Location: " + Objects.requireNonNullElse(info.location().city(), "unknown")
                + ", " + Objects.requireNonNullElse(info.location().country(), "unknown"));
        System.out.println("ISP:      " + Objects.requireNonNullElse(info.network().isp(), "unknown"));
    }
}
