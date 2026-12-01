% webread decodes JSON responses into a struct automatically
options = weboptions('Timeout', 10);
info = webread('https://ip.audvy.me/api/json', options);

fprintf('IP:       %s (IPv%d)\n', info.ip, info.ipVersion);
fprintf('Location: %s, %s\n', orUnknown(info.location.city), orUnknown(info.location.country));
fprintf('ISP:      %s\n', orUnknown(info.network.isp));

function value = orUnknown(value)
    % JSON null arrives as [] (empty)
    if isempty(value)
        value = 'unknown';
    end
end
