# GRAB Usage

```bash
grab [TYPE] [OPTIONS] URL
grab --help
grab --check
grab --logs
```

Types: `--generic`, `--video`, `--audio`, `--image`, `--document`, `--page`, `--site`, `--script`, `--archive`. The default is generic. Use one type selector only. Storage roots are `internal` (the default), `sdcard`, and `termux`.

Examples:

```bash
grab 'https://example.org/archive.zip'
grab --image 'https://example.org/photo.webp' --output "/storage/emulated/0/Pictures"
grab --page 'https://example.org/' --filename index.html
grab --dry-run --script 'https://example.org/setup.sh'
grab --discover 'https://example.org/'
grab --discover-match mp4 'https://example.org/gallery'
grab -- 'https://example.org/file?download=1&token=abc'
```

Use `--force-direct` with `--video` or `--audio` to bypass `yt-dlp` and attempt a direct `curl` download. GRAB recognizes media extensions in the URL path even when the URL has query parameters, such as signed download tokens. The original URL is preserved for the request.

The `--output` value is a directory. `--filename` is a single filename, not a path. Existing files receive a numbered suffix by default. `--overwrite` requires `--filename`; note that explicit overwrite handling must be verified in the installed build before relying on it.

Storage examples:

```bash
grab --storage internal 'https://example.org/file.zip'
grab --storage sdcard --archive 'https://example.org/archive.tar.xz'
grab --storage termux --script 'https://example.org/setup.sh'
```

The microSD path is configured in `~/.config/grab/grab.conf`. It must be an absolute path to an existing, writable directory. Use `grab --config` to create/edit that file and `grab --config-show` to inspect the effective configuration.

Downloads ask for confirmation by default. Use `--yes` to bypass confirmation for one invocation, or set `[download] confirm=false` to disable it in configuration. Non-interactive downloads fail closed unless one of those bypasses is used. Dry runs never prompt or transfer data.


## URL discovery

Use `grab --discover 'https://example.org/'` to fetch an HTML page and inspect its links. GRAB resolves relative and protocol-relative links, filters non-HTTP targets, classifies common file extensions, and displays all extracted candidates from the inspected page; there is no fixed 200-candidate cutoff. The existing 10 MiB HTML inspection limit still bounds the source document. Select candidate numbers, then confirm the download operation separately unless confirmation is disabled in configuration or `--yes` is supplied. Entering `n` or pressing Enter at the selection prompt downloads nothing. `--dry-run --discover URL` preserves dry-run behavior for selected candidates and never transfers them.

`grab --discover-list URL` emits tab-separated candidate records for frontends such as GRABITUI. It only inspects the page; it never downloads a discovered candidate. Discovery is limited to the supplied page and does not recursively crawl linked pages. HTML inspection is capped at 10 MiB. Downloaded content is never executed.


### GRABITUI Discovery workspace

The Discovery screen presents the full candidate list in a table. Search and category filters change only which rows are visible; they do not remove candidates from the loaded result set. Select a row to inspect its URL, download it, or follow it when it is classified as a page. Page navigation maintains a back history. URL inspection is on-demand for the selected candidate only; the interface does not send status requests for every candidate. Discovery fetching runs asynchronously.

### Source URL matching

Use `grab --discover-match EXT PAGE_URL` for a simple source scan. GRAB fetches the page with curl, finds absolute HTTP(S) URLs in the returned source, filters URLs whose path ends in the requested extension (for example `mp4` or `zip`), and asks separately before each candidate download. Query strings on matched URLs are preserved. Each accepted, declined, failed, or completed candidate is recorded in the normal GRAB log. Use `--yes` to bypass each prompt for that invocation, or `--dry-run` to inspect matches without prompting or downloading. This is a single-page source scan, not a recursive crawler or a JavaScript execution engine.
