// Google Apps Script — note this reports the IP of Google's servers, not yours.
function logIpInfo() {
  const response = UrlFetchApp.fetch('https://ip.audvy.me/api/json', { muteHttpExceptions: true });
  if (response.getResponseCode() !== 200) {
    throw new Error(`HTTP ${response.getResponseCode()}`);
  }

  const info = JSON.parse(response.getContentText());
  Logger.log(`IP:       ${info.ip} (IPv${info.ipVersion})`);
  Logger.log(`Location: ${info.location.city ?? 'unknown'}, ${info.location.country ?? 'unknown'}`);
  Logger.log(`ISP:      ${info.network.isp ?? 'unknown'}`);
}
