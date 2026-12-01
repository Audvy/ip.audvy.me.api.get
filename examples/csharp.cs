// .NET 8+ — uses System.Text.Json via System.Net.Http.Json (built in, no packages needed)
using System.Net.Http.Json;

using var http = new HttpClient { Timeout = TimeSpan.FromSeconds(10) };

// GetFromJsonAsync uses JsonSerializerDefaults.Web, so camelCase JSON maps onto PascalCase properties.
IpInfo info = await http.GetFromJsonAsync<IpInfo>("https://ip.audvy.me/api/json")
              ?? throw new InvalidOperationException("Empty response");

Console.WriteLine($"IP:       {info.Ip} (IPv{info.IpVersion})");
Console.WriteLine($"Location: {info.Location.City ?? "unknown"}, {info.Location.Country ?? "unknown"}");
Console.WriteLine($"ISP:      {info.Network.Isp ?? "unknown"}");

public record IpInfo(string Ip, int IpVersion, Location Location, Network Network);
public record Location(string? City, string? Region, string? Country, string? CountryCode,
                       double? Latitude, double? Longitude, string? TimeZone);
public record Network(long? Asn, string? Isp, string? Organization);
