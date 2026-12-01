using System.Net;
using Amazon.Lambda.APIGatewayEvents;
using Amazon.Lambda.Core;

// Assembly attribute to enable the Lambda function's JSON input to be converted into a .NET class.
[assembly: LambdaSerializer(typeof(Amazon.Lambda.Serialization.SystemTextJson.DefaultLambdaJsonSerializer))]

namespace ipaudvymeapi;

public class Function
{
    /// <summary>
    /// The function handler for https://ip.audvy.me/api, the API documentation page.
    /// </summary>
    /// <param name="request">The API Gateway event for the Lambda function handler to process.</param>
    /// <param name="context">The ILambdaContext that provides methods for logging and describing the Lambda environment.</param>
    public APIGatewayProxyResponse FunctionHandler(APIGatewayProxyRequest request, ILambdaContext context)
    {
        try
        {
            context.Logger.LogInformation($"Processing request: {request?.HttpMethod} {request?.Path}");

            var headers = new Dictionary<string, string>
            {
                { "Content-Type", "text/html; charset=utf-8" },
                { "Cache-Control", "public, max-age=300" },
                { "ETag", PageBuilder.ETag },
                { "X-Content-Type-Options", "nosniff" },
                { "Referrer-Policy", "strict-origin-when-cross-origin" },
            };

            // Let browsers revalidate cheaply.
            string? ifNoneMatch = request?.Headers?
                .FirstOrDefault(h => string.Equals(h.Key, "If-None-Match", StringComparison.OrdinalIgnoreCase)).Value;
            if (ifNoneMatch is not null && ifNoneMatch.Split(',').Any(tag => tag.Trim() == PageBuilder.ETag))
            {
                return new APIGatewayProxyResponse { StatusCode = (int)HttpStatusCode.NotModified, Headers = headers };
            }

            bool isHead = string.Equals(request?.HttpMethod, "HEAD", StringComparison.OrdinalIgnoreCase);
            return new APIGatewayProxyResponse
            {
                StatusCode = (int)HttpStatusCode.OK,
                Body = isHead ? "" : PageBuilder.Html,
                Headers = headers,
            };
        }
        catch (Exception ex)
        {
            context.Logger.LogError($"Error processing request: {ex}");
            return new APIGatewayProxyResponse
            {
                StatusCode = (int)HttpStatusCode.InternalServerError,
                Body = "Internal server error",
                Headers = new Dictionary<string, string> { { "Content-Type", "text/plain; charset=utf-8" } },
            };
        }
    }
}
