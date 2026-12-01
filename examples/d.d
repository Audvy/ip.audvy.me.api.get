import std.json;
import std.net.curl : get;
import std.stdio;

string text(JSONValue obj, string key)
{
    auto value = key in obj;
    return value && value.type == JSONType.string ? value.str : "unknown";
}

void main()
{
    JSONValue info = parseJSON(get("https://ip.audvy.me/api/json"));
    auto location = info["location"];

    writeln("IP:       ", info["ip"].str, " (IPv", info["ipVersion"].integer, ")");
    writeln("Location: ", text(location, "city"), ", ", text(location, "country"));
    writeln("ISP:      ", text(info["network"], "isp"));
}
