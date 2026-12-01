import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking  // Linux
#endif

struct IPInfo: Decodable {
    let ip: String
    let ipVersion: Int
    let location: Location
    let network: Network

    struct Location: Decodable {
        let city: String?
        let region: String?
        let country: String?
    }

    struct Network: Decodable {
        let asn: Int?
        let isp: String?
    }
}

let url = URL(string: "https://ip.audvy.me/api/json")!
let (data, _) = try await URLSession.shared.data(from: url)
let info = try JSONDecoder().decode(IPInfo.self, from: data)

print("IP:       \(info.ip) (IPv\(info.ipVersion))")
print("Location: \(info.location.city ?? "unknown"), \(info.location.country ?? "unknown")")
print("ISP:      \(info.network.isp ?? "unknown")")
