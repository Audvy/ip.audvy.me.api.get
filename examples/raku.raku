# zef install HTTP::Tiny JSON::Fast IO::Socket::SSL
use HTTP::Tiny;
use JSON::Fast;

my %response = HTTP::Tiny.new(:timeout(10)).get('https://ip.audvy.me/api/json');
die "Request failed: %response<status>" unless %response<success>;

my %info = from-json(%response<content>.decode);

say "IP:       %info<ip> (IPv%info<ipVersion>)";
say "Location: {%info<location><city> // 'unknown'}, {%info<location><country> // 'unknown'}";
say "ISP:      {%info<network><isp> // 'unknown'}";
