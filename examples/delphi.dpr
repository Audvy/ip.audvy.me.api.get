program IpInfo;

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.JSON, System.Net.HttpClient;

function Text(Info: TJSONObject; const Path: string): string;
var
  Value: TJSONValue;
begin
  Value := Info.FindValue(Path);
  if (Value = nil) or (Value is TJSONNull) then
    Result := 'unknown'
  else
    Result := Value.Value;
end;

var
  Client: THTTPClient;
  Info: TJSONObject;
begin
  Client := THTTPClient.Create;
  try
    Info := TJSONObject.ParseJSONValue(
      Client.Get('https://ip.audvy.me/api/json').ContentAsString(TEncoding.UTF8)) as TJSONObject;
    try
      Writeln('IP:       ', Text(Info, 'ip'), ' (IPv', Text(Info, 'ipVersion'), ')');
      Writeln('Location: ', Text(Info, 'location.city'), ', ', Text(Info, 'location.country'));
      Writeln('ISP:      ', Text(Info, 'network.isp'));
    finally
      Info.Free;
    end;
  finally
    Client.Free;
  end;
end.
