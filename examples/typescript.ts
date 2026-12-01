interface IpInfo {
  ip: string;
  ipVersion: 4 | 6;
  location: {
    city: string | null;
    region: string | null;
    country: string | null;
    countryCode: string | null;
    latitude: number | null;
    longitude: number | null;
    timeZone: string | null;
  };
  network: {
    asn: number | null;
    isp: string | null;
    organization: string | null;
  };
}

async function getIpInfo(): Promise<IpInfo> {
  const response = await fetch("https://ip.audvy.me/api/json", {
    signal: AbortSignal.timeout(10_000),
  });
  if (!response.ok) throw new Error(`HTTP ${response.status}`);
  return (await response.json()) as IpInfo;
}

const info = await getIpInfo();
console.log(`IP:       ${info.ip} (IPv${info.ipVersion})`);
console.log(`Location: ${info.location.city ?? "unknown"}, ${info.location.country ?? "unknown"}`);
console.log(`ISP:      ${info.network.isp ?? "unknown"}`);
