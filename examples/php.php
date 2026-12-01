<?php
// PHP 8+ — json_decode is built in; JSON_THROW_ON_ERROR turns bad JSON into an exception.
$context = stream_context_create(['http' => ['timeout' => 10]]);
$body = file_get_contents('https://ip.audvy.me/api/json', false, $context);
if ($body === false) {
    exit("Request failed\n");
}

$info = json_decode($body, associative: true, flags: JSON_THROW_ON_ERROR);

echo "IP:       {$info['ip']} (IPv{$info['ipVersion']})\n";
echo 'Location: ' . ($info['location']['city'] ?? 'unknown') . ', ' . ($info['location']['country'] ?? 'unknown') . "\n";
echo 'ISP:      ' . ($info['network']['isp'] ?? 'unknown') . "\n";
