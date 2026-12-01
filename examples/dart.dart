// pubspec.yaml: dependencies: http: ^1.2.2
import 'dart:convert';
import 'package:http/http.dart' as http;

class IpInfo {
  final String ip;
  final int ipVersion;
  final String? city;
  final String? country;
  final String? isp;

  IpInfo({required this.ip, required this.ipVersion, this.city, this.country, this.isp});

  factory IpInfo.fromJson(Map<String, dynamic> json) => IpInfo(
        ip: json['ip'] as String,
        ipVersion: json['ipVersion'] as int,
        city: json['location']['city'] as String?,
        country: json['location']['country'] as String?,
        isp: json['network']['isp'] as String?,
      );
}

Future<void> main() async {
  final response = await http.get(Uri.parse('https://ip.audvy.me/api/json'));
  if (response.statusCode != 200) {
    throw Exception('HTTP ${response.statusCode}');
  }

  final info = IpInfo.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  print('IP:       ${info.ip} (IPv${info.ipVersion})');
  print('Location: ${info.city ?? 'unknown'}, ${info.country ?? 'unknown'}');
  print('ISP:      ${info.isp ?? 'unknown'}');
}
