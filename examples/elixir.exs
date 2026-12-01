# Run with: elixir ip.exs  (Req decodes JSON responses automatically)
Mix.install([{:req, "~> 0.5"}])

%{"ip" => ip, "ipVersion" => version, "location" => location, "network" => network} =
  Req.get!("https://ip.audvy.me/api/json").body

IO.puts("IP:       #{ip} (IPv#{version})")
IO.puts("Location: #{location["city"] || "unknown"}, #{location["country"] || "unknown"}")
IO.puts("ISP:      #{network["isp"] || "unknown"}")
