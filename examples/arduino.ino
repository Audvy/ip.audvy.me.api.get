// ESP32 + ArduinoJson 7 (Library Manager: "ArduinoJson" by Benoit Blanchon)
#include <WiFi.h>
#include <WiFiClientSecure.h>
#include <HTTPClient.h>
#include <ArduinoJson.h>

const char* WIFI_SSID = "your-network";
const char* WIFI_PASSWORD = "your-password";

void setup() {
  Serial.begin(115200);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  while (WiFi.status() != WL_CONNECTED) delay(250);

  WiFiClientSecure client;
  client.setInsecure();  // for production, use client.setCACert(rootCA) instead

  HTTPClient http;
  http.begin(client, "https://ip.audvy.me/api/json");
  int status = http.GET();
  if (status != HTTP_CODE_OK) {
    Serial.printf("Request failed: %d\n", status);
    http.end();
    return;
  }

  JsonDocument info;
  DeserializationError error = deserializeJson(info, http.getString());
  http.end();
  if (error) {
    Serial.printf("Invalid JSON: %s\n", error.c_str());
    return;
  }

  Serial.printf("IP:       %s (IPv%d)\n", info["ip"].as<const char*>(), info["ipVersion"].as<int>());
  Serial.printf("Location: %s, %s\n", info["location"]["city"] | "unknown", info["location"]["country"] | "unknown");
  Serial.printf("ISP:      %s\n", info["network"]["isp"] | "unknown");
}

void loop() {}
