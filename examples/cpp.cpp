// C++17 with cpr (HTTP) and nlohmann/json
// vcpkg install cpr nlohmann-json
#include <cpr/cpr.h>
#include <nlohmann/json.hpp>

#include <iostream>
#include <string>

using json = nlohmann::json;

std::string text(const json& obj, const char* key) {
    auto it = obj.find(key);
    return it != obj.end() && it->is_string() ? it->get<std::string>() : "unknown";
}

int main() {
    cpr::Response r = cpr::Get(cpr::Url{"https://ip.audvy.me/api/json"}, cpr::Timeout{10000});
    if (r.status_code != 200) {
        std::cerr << "Request failed: " << r.status_code << ' ' << r.error.message << '\n';
        return 1;
    }

    const json info = json::parse(r.text);
    std::cout << "IP:       " << info.at("ip").get<std::string>() << '\n'
              << "Location: " << text(info.at("location"), "city") << ", "
              << text(info.at("location"), "country") << '\n'
              << "ISP:      " << text(info.at("network"), "isp") << '\n';
}
