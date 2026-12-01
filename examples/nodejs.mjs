// Node.js 18+ (fetch is built in). Save as ip.mjs and run: node ip.mjs
async function getIpInfo() {
  const response = await fetch("https://ip.audvy.me/api/json", {
    signal: AbortSignal.timeout(10_000),
  });
  if (!response.ok) throw new Error(`HTTP ${response.status}`);
  return response.json();
}

try {
  const info = await getIpInfo();
  console.log(`IP:       ${info.ip} (IPv${info.ipVersion})`);
  console.log(`Location: ${info.location.city ?? "unknown"}, ${info.location.country ?? "unknown"}`);
  console.log(`ISP:      ${info.network.isp ?? "unknown"}`);
} catch (error) {
  console.error("Could not get IP info:", error.message);
  process.exitCode = 1;
}
