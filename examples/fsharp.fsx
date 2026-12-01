// F# script (.NET 8+): dotnet fsi ip.fsx — System.Text.Json handles records and options natively
open System.Net.Http
open System.Net.Http.Json

type Location = { City: string option; Region: string option; Country: string option }
type Network = { Asn: int64 option; Isp: string option }
type IpInfo = { Ip: string; IpVersion: int; Location: Location; Network: Network }

let orUnknown = Option.defaultValue "unknown"

task {
    use http = new HttpClient()
    let! info = http.GetFromJsonAsync<IpInfo>("https://ip.audvy.me/api/json")
    printfn "IP:       %s (IPv%d)" info.Ip info.IpVersion
    printfn "Location: %s, %s" (orUnknown info.Location.City) (orUnknown info.Location.Country)
    printfn "ISP:      %s" (orUnknown info.Network.Isp)
}
|> Async.AwaitTask
|> Async.RunSynchronously
