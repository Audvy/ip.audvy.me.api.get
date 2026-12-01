using Amazon.Lambda.APIGatewayEvents;
using Amazon.Lambda.TestUtilities;
using Xunit;

namespace ipaudvymeapi.Tests;

public class FunctionTests
{
    private static APIGatewayProxyResponse Invoke(string method = "GET", Dictionary<string, string>? headers = null) =>
        new Function().FunctionHandler(
            new APIGatewayProxyRequest { HttpMethod = method, Path = "/api", Headers = headers ?? new() },
            new TestLambdaContext());

    [Fact]
    public void ServesSelfContainedHtmlPage()
    {
        var response = Invoke();

        Assert.Equal(200, response.StatusCode);
        Assert.StartsWith("text/html", response.Headers["Content-Type"]);
        Assert.Contains("<title>API Docs · ip.audvy.me</title>", response.Body);

        // Local assets are inlined, not referenced.
        Assert.DoesNotContain("href=\"styles.css\"", response.Body);
        Assert.DoesNotContain("src=\"examples.js\"", response.Body);
        Assert.DoesNotContain("src=\"docs.js\"", response.Body);
        Assert.Contains("<style>", response.Body);
        Assert.Contains("window.IP_API_EXAMPLES", response.Body);
        Assert.Contains("data:image/x-icon;base64,", response.Body);
    }

    [Fact]
    public void IncludesAllLanguageExamples()
    {
        var body = Invoke().Body;
        foreach (var id in new[] { "\"csharp\"", "\"python\"", "\"rust\"", "\"zig\"", "\"arduino\"" })
            Assert.Contains($"\"id\": {id}", body);
    }

    [Fact]
    public void ReturnsNotModifiedForMatchingETag()
    {
        string etag = Invoke().Headers["ETag"];
        var response = Invoke(headers: new() { ["if-none-match"] = etag });

        Assert.Equal(304, response.StatusCode);
        Assert.True(string.IsNullOrEmpty(response.Body));
    }

    [Fact]
    public void HeadReturnsHeadersOnly()
    {
        var response = Invoke("HEAD");
        Assert.Equal(200, response.StatusCode);
        Assert.Equal("", response.Body);
    }
}
