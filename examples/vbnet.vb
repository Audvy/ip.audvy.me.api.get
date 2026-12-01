' .NET 8+ — System.Text.Json via System.Net.Http.Json (built in)
Imports System.Net.Http
Imports System.Net.Http.Json

Public Class GeoLocation
    Public Property City As String
    Public Property Region As String
    Public Property Country As String
End Class

Public Class NetworkInfo
    Public Property Asn As Long?
    Public Property Isp As String
End Class

Public Class IpInfo
    Public Property Ip As String
    Public Property IpVersion As Integer
    Public Property Location As GeoLocation
    Public Property Network As NetworkInfo
End Class

Module Program
    Sub Main()
        MainAsync().GetAwaiter().GetResult()
    End Sub

    Private Async Function MainAsync() As Task
        Using http As New HttpClient()
            Dim info = Await http.GetFromJsonAsync(Of IpInfo)("https://ip.audvy.me/api/json")
            Console.WriteLine($"IP:       {info.Ip} (IPv{info.IpVersion})")
            Console.WriteLine($"Location: {If(info.Location.City, "unknown")}, {If(info.Location.Country, "unknown")}")
            Console.WriteLine($"ISP:      {If(info.Network.Isp, "unknown")}")
        End Using
    End Function
End Module
