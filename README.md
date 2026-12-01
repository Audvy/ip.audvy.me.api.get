## https://ip.audvy.me/api

Part of https://ip.audvy.me.

Documentation page for the ip.audvy.me JSON API (`GET https://ip.audvy.me/api/json`), styled to match https://audvy.me.
It includes a live "try it" request, the full response schema and copy-paste examples in 44 languages, chosen from a drop-down.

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

Syntax highlighting uses Prism 1.29.0 from cdnjs. Each language's grammar loads on demand.

### Editing examples

1. Edit or add a file in `examples/` (add new languages to `LANGUAGES` in `build_examples.py`)
2. `python3 build_examples.py`
3. Upload `api.html`, `styles.css`, `docs.js` and `examples.js` to the `ip.audvy.me.api.get` S3 bucket
