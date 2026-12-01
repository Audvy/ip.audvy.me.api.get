%% Erlang/OTP 27+ (built-in json module)
-module(ip_info).
-export([main/0]).

main() ->
    {ok, _} = application:ensure_all_started([inets, ssl]),
    HttpOptions = [{ssl, httpc:ssl_verify_host_options(true)}, {timeout, 10000}],
    {ok, {{_, 200, _}, _Headers, Body}} =
        httpc:request(get, {"https://ip.audvy.me/api/json", []}, HttpOptions, [{body_format, binary}]),

    #{<<"ip">> := Ip, <<"location">> := Location, <<"network">> := Network} = json:decode(Body),
    io:format("IP:       ~ts~n", [Ip]),
    io:format("Location: ~ts, ~ts~n", [text(maps:get(<<"city">>, Location)),
                                        text(maps:get(<<"country">>, Location))]),
    io:format("ISP:      ~ts~n", [text(maps:get(<<"isp">>, Network))]).

text(null) -> <<"unknown">>;
text(Value) -> Value.
