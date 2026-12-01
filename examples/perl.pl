use strict;
use warnings;
use HTTP::Tiny;            # HTTPS needs IO::Socket::SSL installed
use JSON::PP qw(decode_json);

binmode STDOUT, ":encoding(UTF-8)";

my $response = HTTP::Tiny->new(timeout => 10)->get('https://ip.audvy.me/api/json');
die "Request failed: $response->{status} $response->{reason}\n" unless $response->{success};

my $info     = decode_json($response->{content});
my $location = $info->{location};

printf "IP:       %s (IPv%d)\n", $info->{ip}, $info->{ipVersion};
printf "Location: %s, %s\n", $location->{city} // 'unknown', $location->{country} // 'unknown';
printf "ISP:      %s\n", $info->{network}{isp} // 'unknown';
