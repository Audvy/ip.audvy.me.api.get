// Runs in any modern browser (inside <script type="module"> or the DevTools console).
// The API sends Access-Control-Allow-Origin: *, so it can be called from any website.
const response = await fetch("https://ip.audvy.me/api/json");
if (!response.ok) throw new Error(`HTTP ${response.status}`);

const { ip, location, network } = await response.json();

console.log(`IP:       ${ip}`);
console.log(`Location: ${location.city ?? "unknown"}, ${location.country ?? "unknown"}`);
console.log(`ISP:      ${network.isp ?? "unknown"}`);
