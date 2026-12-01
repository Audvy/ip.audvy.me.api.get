(* opam install cohttp-lwt-unix tls-lwt yojson
   dune: (executable (name ip) (libraries cohttp-lwt-unix yojson)) *)
open Lwt.Syntax

let fetch url =
  Lwt_main.run
    (let* _response, body = Cohttp_lwt_unix.Client.get (Uri.of_string url) in
     Cohttp_lwt.Body.to_string body)

let () =
  let open Yojson.Safe.Util in
  let info = Yojson.Safe.from_string (fetch "https://ip.audvy.me/api/json") in
  let text key json = json |> member key |> to_string_option |> Option.value ~default:"unknown" in
  let location = member "location" info in
  Printf.printf "IP:       %s (IPv%d)\n" (text "ip" info) (info |> member "ipVersion" |> to_int);
  Printf.printf "Location: %s, %s\n" (text "city" location) (text "country" location);
  Printf.printf "ISP:      %s\n" (text "isp" (member "network" info))
