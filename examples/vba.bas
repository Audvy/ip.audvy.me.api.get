' Excel / Access VBA using VBA-JSON (https://github.com/VBA-tools/VBA-JSON):
' import JsonConverter.bas and add a reference to "Microsoft Scripting Runtime".
Public Sub ShowIpInfo()
    Dim http As Object
    Set http = CreateObject("MSXML2.ServerXMLHTTP.6.0")
    http.Open "GET", "https://ip.audvy.me/api/json", False
    http.send

    If http.Status <> 200 Then
        MsgBox "Request failed: HTTP " & http.Status
        Exit Sub
    End If

    Dim info As Dictionary
    Set info = JsonConverter.ParseJson(http.responseText)

    Debug.Print "IP:       " & info("ip") & " (IPv" & info("ipVersion") & ")"
    Debug.Print "Location: " & OrUnknown(info("location")("city")) & ", " & OrUnknown(info("location")("country"))
    Debug.Print "ISP:      " & OrUnknown(info("network")("isp"))
End Sub

Private Function OrUnknown(ByVal value As Variant) As String
    If IsNull(value) Then OrUnknown = "unknown" Else OrUnknown = value
End Function
