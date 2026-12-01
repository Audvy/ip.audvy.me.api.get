using System.Reflection;
using System.Security.Cryptography;
using System.Text;

namespace ipaudvymeapi;

/// <summary>
/// Builds the docs page once per Lambda container: api.html with styles.css, examples.js, docs.js
/// and icon.ico inlined, so a single API Gateway route (/api) serves everything.
/// </summary>
public static class PageBuilder
{
    private static readonly Lazy<(string Html, string ETag)> Page = new(Build);

    public static string Html => Page.Value.Html;
    public static string ETag => Page.Value.ETag;

    private static (string, string) Build()
    {
        string html = ReadText("api.html");

        html = Replace(html, "<link href=\"styles.css\" rel=\"stylesheet\" />",
            $"<style>\n{ReadText("styles.css")}\n</style>");

        // Inline module scripts are deferred and run in document order with the other deferred
        // scripts, so examples.js and docs.js still run after Prism and after the page is parsed.
        html = Replace(html, "<script defer src=\"examples.js\"></script>",
            $"<script type=\"module\">\n{ScriptSafe(ReadText("examples.js"))}\n</script>");
        html = Replace(html, "<script defer src=\"docs.js\"></script>",
            $"<script type=\"module\">\n{ScriptSafe(ReadText("docs.js"))}\n</script>");

        html = Replace(html, "href=\"icon.ico\"",
            $"href=\"data:image/x-icon;base64,{Convert.ToBase64String(ReadBytes("icon.ico"))}\"");

        string etag = "\"" + Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(html)))[..16].ToLowerInvariant() + "\"";
        return (html, etag);
    }

    private static string Replace(string html, string find, string replacement)
    {
        if (!html.Contains(find, StringComparison.Ordinal))
            throw new InvalidOperationException($"api.html no longer contains `{find}`; update PageBuilder.");
        return html.Replace(find, replacement, StringComparison.Ordinal);
    }

    // A literal "</script" inside inline JavaScript would end the tag early.
    private static string ScriptSafe(string js) => js.Replace("</script", "<\\/script", StringComparison.OrdinalIgnoreCase);

    private static string ReadText(string name) => Encoding.UTF8.GetString(ReadBytes(name));

    private static byte[] ReadBytes(string name)
    {
        using var stream = Assembly.GetExecutingAssembly().GetManifestResourceStream("site/" + name)
            ?? throw new FileNotFoundException($"Embedded resource site/{name} not found");
        using var memory = new MemoryStream();
        stream.CopyTo(memory);
        return memory.ToArray();
    }
}
