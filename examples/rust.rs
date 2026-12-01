// Cargo.toml:
// [dependencies]
// reqwest = { version = "0.12", features = ["blocking", "json"] }
// serde = { version = "1", features = ["derive"] }
use serde::Deserialize;

#[derive(Debug, Deserialize)]
#[serde(rename_all = "camelCase")]
struct IpInfo {
    ip: String,
    ip_version: u8,
    location: Location,
    network: Network,
}

#[derive(Debug, Deserialize)]
struct Location {
    city: Option<String>,
    country: Option<String>,
}

#[derive(Debug, Deserialize)]
struct Network {
    isp: Option<String>,
}

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let info: IpInfo = reqwest::blocking::get("https://ip.audvy.me/api/json")?
        .error_for_status()?
        .json()?;

    let unknown = |s: &Option<String>| s.clone().unwrap_or_else(|| "unknown".into());
    println!("IP:       {} (IPv{})", info.ip, info.ip_version);
    println!("Location: {}, {}", unknown(&info.location.city), unknown(&info.location.country));
    println!("ISP:      {}", unknown(&info.network.isp));
    Ok(())
}
