## https://ip.audvy.me/api

Part of https://ip.audvy.me.

Documentation page for the ip.audvy.me JSON API (`GET https://ip.audvy.me/api/json`), styled to match https://audvy.me.
It includes a live "try it" request, the full response schema and copy-paste examples in 44 languages, chosen from a drop-down.

Hosted in the `ip.audvy.me.api.get` S3 bucket and deployed automatically from `main` with GitHub Actions. See [DEPLOYMENT.md](DEPLOYMENT.md).

### Files

| File | Purpose |
| --- | --- |
| `api.html` | The page |
| `styles.css` | Styles (audvy.me design tokens + syntax-highlighting theme) |
| `docs.js` | Language picker, copy buttons, live request |
| `examples.js` | **Generated**: example code for every language |
| `examples/` | Source of each example (one file per language) |
| `build_examples.py` | Builds `examples.js` from `examples/` |
| `icon.ico`, `logo.png` | Images |
| `build_site.py` | Builds `dist/` for S3, rewriting asset links to versioned bucket URLs |
| `.github/workflows/deploy-s3.yml` | Build, check and deploy to S3 |

Syntax highlighting uses Prism 1.29.0 from cdnjs. Each language's grammar loads on demand.

### Editing examples

1. Edit or add a file in `examples/` (add new languages to `LANGUAGES` in `build_examples.py`)
2. `python3 build_examples.py` (CI fails if `examples.js` is out of date)
3. Commit and push to `main`. GitHub Actions builds the site and uploads it to S3.

To preview locally, open `api.html` in a browser, or run `python3 build_site.py` and open `dist/api.html` to see exactly what will be deployed.
