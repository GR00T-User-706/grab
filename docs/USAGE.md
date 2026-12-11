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


## URL discovery

Use `grab --discover 'https://example.org/'` to fetch an HTML page and inspect its links. GRAB resolves relative and protocol-relative links, filters non-HTTP targets, classifies common file extensions, and displays up to 200 candidates. Select candidate numbers, then confirm the download operation separately. Entering `n` or pressing Enter at the selection prompt downloads nothing.

`grab --discover-list URL` emits tab-separated candidate records for frontends such as GRABITUI. It only inspects the page; it never downloads a discovered candidate. Discovery is limited to the supplied page and does not recursively crawl linked pages. HTML inspection is capped at 10 MiB. Downloaded content is never executed.
