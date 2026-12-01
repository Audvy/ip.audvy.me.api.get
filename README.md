## https://ip.audvy.me/api

Part of https://ip.audvy.me.

Documentation page for the ip.audvy.me JSON API (`GET https://ip.audvy.me/api/json`), styled to match https://audvy.me.
It includes a live "try it" request, the full response schema and copy-paste examples in 44 languages, chosen from a drop-down.

Runs on AWS Lambda (`ip-audvy-me-api`) and deploys automatically from `main` with GitHub Actions. See [DEPLOYMENT.md](DEPLOYMENT.md).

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
| `ipaudvymeapi/` | Lambda that serves the page, with all of the above inlined into one response |
| `tests/` | Tests for the Lambda |

Syntax highlighting uses Prism 1.29.0 from cdnjs. Each language's grammar loads on demand.

### Editing examples

1. Edit or add a file in `examples/` (add new languages to `LANGUAGES` in `build_examples.py`)
2. `python3 build_examples.py`
3. Commit and push to `main`. GitHub Actions builds, tests and deploys the Lambda.
