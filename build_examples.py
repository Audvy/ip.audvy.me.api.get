#!/usr/bin/env python3
"""Builds examples.js (used by api.html) from the source files in examples/.

Edit or add an example:
  1. Change / add the source file in examples/
  2. Add / update its entry in LANGUAGES below
  3. Run:  python3 build_examples.py
  4. Upload api.html, styles.css, docs.js and examples.js to the S3 bucket
"""
import json
from pathlib import Path

ROOT = Path(__file__).parent

# Order here is the order in the drop-down.
# id, display name, source file, Prism language, file name shown, group, install command, note
LANGUAGES = [
    # --- Most popular -------------------------------------------------------
    ("csharp", "C#", "csharp.cs", "csharp", "Program.cs", "Popular", "", "Uses System.Text.Json through System.Net.Http.Json. Both ship with .NET 8+, so there's nothing to install. The JSON maps straight onto records."),
    ("python", "Python", "python.py", "python", "ip.py", "Popular", "pip install requests", "requests decodes the JSON for you with response.json()."),
    ("javascript", "JavaScript (Browser)", "javascript.js", "javascript", "ip.js", "Popular", "", "The API sends CORS headers, so you can call it from any web page."),
    ("nodejs", "Node.js", "nodejs.mjs", "javascript", "ip.mjs", "Popular", "", "Node.js 18+ has fetch built in, so there are no dependencies."),
    ("typescript", "TypeScript", "typescript.ts", "typescript", "ip.ts", "Popular", "", "Fully typed response. Runs in Node.js 22+, Deno, Bun or the browser."),
    ("java", "Java", "java.java", "java", "Main.java", "Popular", "com.fasterxml.jackson.core:jackson-databind:2.18.2", "Java 17+ HttpClient plus Jackson, deserializing into records."),
    ("go", "Go", "go.go", "go", "main.go", "Popular", "", "Standard library only: net/http and encoding/json."),
    ("rust", "Rust", "rust.rs", "rust", "main.rs", "Popular", "cargo add reqwest --features blocking,json && cargo add serde --features derive", "Uses serde to deserialize into typed structs. Option<T> covers null fields."),
    ("cpp", "C++", "cpp.cpp", "cpp", "main.cpp", "Popular", "vcpkg install cpr nlohmann-json", "Uses cpr for HTTP and nlohmann/json for parsing."),
    ("c", "C", "c.c", "c", "ip.c", "Popular", "sudo apt install libcurl4-openssl-dev libcjson-dev", "Uses libcurl for HTTP and cJSON for parsing. Build with: cc ip.c -lcurl -lcjson"),
    ("php", "PHP", "php.php", "php", "ip.php", "Popular", "", "PHP 8+. json_decode with JSON_THROW_ON_ERROR."),
    ("kotlin", "Kotlin", "kotlin.kt", "kotlin", "Main.kt", "Popular", 'implementation("org.jetbrains.kotlinx:kotlinx-serialization-json:1.7.3")', "Uses kotlinx.serialization with @Serializable data classes. Apply the kotlin(\"plugin.serialization\") Gradle plugin."),
    ("swift", "Swift", "swift.swift", "swift", "main.swift", "Popular", "", "Uses Codable and async/await URLSession. Works on Apple platforms and Linux."),
    ("ruby", "Ruby", "ruby.rb", "ruby", "ip.rb", "Popular", "", "Standard library only: net/http and json."),
    ("dart", "Dart / Flutter", "dart.dart", "dart", "main.dart", "Popular", "dart pub add http", "Uses package:http and dart:convert. Works the same in Flutter apps."),
    ("bash", "Bash (curl + jq)", "bash.sh", "bash", "ip.sh", "Popular", "sudo apt install curl jq", "Uses jq to read fields, with // \"unknown\" as the fallback when a value is null."),
    ("powershell", "PowerShell", "powershell.ps1", "powershell", "ip.ps1", "Popular", "", "Invoke-RestMethod turns the JSON into objects automatically. PowerShell 7+."),

    # --- More languages -----------------------------------------------------
    ("objectivec", "Objective-C", "objectivec.m", "objectivec", "main.m", "More languages", "", "Uses NSURLSession with NSJSONSerialization."),
    ("scala", "Scala", "scala.scala", "scala", "ip.scala", "More languages", "scala-cli run ip.scala", "Scala 3 with sttp client4 and uJson. Dependencies are declared at the top of the file."),
    ("r", "R", "r.r", "r", "ip.R", "More languages", 'install.packages("httr2")', "httr2's resp_body_json() parses the response with jsonlite."),
    ("perl", "Perl", "perl.pl", "perl", "ip.pl", "More languages", "cpanm IO::Socket::SSL", "Core modules only (HTTP::Tiny and JSON::PP). HTTPS also needs IO::Socket::SSL."),
    ("lua", "Lua", "lua.lua", "lua", "ip.lua", "More languages", "luarocks install luasec dkjson", "Uses LuaSec for HTTPS and dkjson for parsing."),
    ("haskell", "Haskell", "haskell.hs", "haskell", "Main.hs", "More languages", "cabal install --lib aeson http-conduit", "aeson decodes into records through Generic deriving."),
    ("elixir", "Elixir", "elixir.exs", "elixir", "ip.exs", "More languages", "", "Req decodes JSON responses automatically. Mix.install fetches it on first run."),
    ("erlang", "Erlang", "erlang.erl", "erlang", "ip_info.erl", "More languages", "", "Erlang/OTP 27+ with the built-in json module and httpc."),
    ("clojure", "Clojure", "clojure.clj", "clojure", "core.clj", "More languages", "", "clj-http with {:as :json} parses the response using Cheshire."),
    ("fsharp", "F#", "fsharp.fsx", "fsharp", "ip.fsx", "More languages", "", "System.Text.Json handles F# records and option types natively (.NET 8+)."),
    ("vbnet", "Visual Basic .NET", "vbnet.vb", "vbnet", "Program.vb", "More languages", "", "Uses System.Text.Json via System.Net.Http.Json (.NET 8+)."),
    ("julia", "Julia", "julia.jl", "julia", "ip.jl", "More languages", 'using Pkg; Pkg.add(["HTTP", "JSON3"])', "JSON3 gives you property access (info.location.city)."),
    ("matlab", "MATLAB", "matlab.m", "matlab", "ip_info.m", "More languages", "", "webread decodes the JSON into a struct automatically."),
    ("groovy", "Groovy", "groovy.groovy", "groovy", "ip.groovy", "More languages", "", "Uses JsonSlurper from Groovy's built-in groovy.json package."),
    ("nim", "Nim", "nim.nim", "nim", "ip.nim", "More languages", "nim c -d:ssl -r ip.nim", "Standard library only: std/httpclient and std/json."),
    ("crystal", "Crystal", "crystal.cr", "crystal", "ip.cr", "More languages", "", "JSON::Serializable maps the response onto typed structs."),
    ("ocaml", "OCaml", "ocaml.ml", "ocaml", "ip.ml", "More languages", "opam install cohttp-lwt-unix tls-lwt yojson", "Uses cohttp for HTTP and Yojson for parsing."),
    ("delphi", "Delphi / Object Pascal", "delphi.dpr", "pascal", "IpInfo.dpr", "More languages", "", "Uses THTTPClient and System.JSON, both included with Delphi."),
    ("d", "D", "d.d", "d", "app.d", "More languages", "", "Standard library only: std.net.curl and std.json."),
    ("zig", "Zig", "zig.zig", "zig", "main.zig", "More languages", "", "Standard library only: std.http.Client and std.json.parseFromSlice. For Zig 0.13 / 0.14."),
    ("raku", "Raku", "raku.raku", "perl", "ip.raku", "More languages", "zef install HTTP::Tiny JSON::Fast IO::Socket::SSL", "Uses HTTP::Tiny and JSON::Fast."),
    ("commonlisp", "Common Lisp", "commonlisp.lisp", "lisp", "ip.lisp", "More languages", "", "Uses Dexador for HTTP and jzon for JSON, both loaded via Quicklisp."),
    ("racket", "Racket", "racket.rkt", "racket", "ip.rkt", "More languages", "", "Uses Racket's built-in net/url and json libraries."),
    ("prolog", "Prolog (SWI)", "prolog.pl", "prolog", "ip.pl", "More languages", "", "Uses http_open and json_read_dict from SWI-Prolog's standard library."),

    # --- Platforms ----------------------------------------------------------
    ("vba", "VBA (Excel / Access)", "vba.bas", "visual-basic", "IpInfo.bas", "Platforms", "", "Needs VBA-JSON (JsonConverter.bas) and a reference to Microsoft Scripting Runtime."),
    ("appsscript", "Google Apps Script", "appsscript.gs", "javascript", "Code.gs", "Platforms", "", "Runs on Google's servers, so it reports Google's IP address, not yours."),
    ("arduino", "Arduino (ESP32)", "arduino.ino", "cpp", "ip_info.ino", "Platforms", "", "ESP32 with HTTPClient and ArduinoJson 7. Set your Wi-Fi credentials first."),
]


def main() -> None:
    examples = []
    seen = set()
    for lang_id, name, source, prism, filename, group, install, note in LANGUAGES:
        assert lang_id not in seen, f"duplicate id {lang_id}"
        seen.add(lang_id)
        code = (ROOT / "examples" / source).read_text(encoding="utf-8").rstrip() + "\n"
        examples.append({
            "id": lang_id, "name": name, "prism": prism, "filename": filename,
            "group": group, "install": install, "note": note, "code": code,
        })

    unused = {p.name for p in (ROOT / "examples").iterdir()} - {l[2] for l in LANGUAGES}
    assert not unused, f"example files missing from LANGUAGES: {unused}"

    payload = json.dumps(examples, ensure_ascii=False, indent=1)
    # Escape "</" so example code can never close a <script> tag if this is ever inlined.
    payload = payload.replace("</", "<\\/")
    out = ROOT / "examples.js"
    out.write_text(
        "// Generated by build_examples.py from the files in examples/. Do not edit by hand.\n"
        f"window.IP_API_EXAMPLES = {payload};\n",
        encoding="utf-8",
    )
    print(f"Wrote {out.name}: {len(examples)} languages")


if __name__ == "__main__":
    main()
