% SWI-Prolog: swipl ip.pl
:- use_module(library(http/http_open)).
:- use_module(library(http/json)).

:- initialization(main, main).

text(null, unknown) :- !.
text(Value, Value).

main :-
    setup_call_cleanup(
        http_open('https://ip.audvy.me/api/json', In, [timeout(10)]),
        json_read_dict(In, Info),
        close(In)),
    text(Info.location.city, City),
    text(Info.location.country, Country),
    text(Info.network.isp, Isp),
    format("IP:       ~w (IPv~w)~n", [Info.ip, Info.ipVersion]),
    format("Location: ~w, ~w~n", [City, Country]),
    format("ISP:      ~w~n", [Isp]).
