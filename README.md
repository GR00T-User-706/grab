# GRAB

GRAB is a modular downloader for Termux on Android. The current download engine and primary CLI are Bash/curl; the Textual frontend and the new standalone URL inspector use Python. It uses `curl` for direct HTTP/HTTPS downloads and supports category-specific destinations, filename collision avoidance, logs, configuration, dry runs, and optional `yt-dlp`/`wget` integrations.

## Requirements

- Termux with Bash and curl; no root or desktop environment required.
- Android shared-storage access for default shared destinations. Run `termux-setup-storage`.
- Optional: `yt-dlp` for supported media platform extraction; `wget` for website mirroring; `ffmpeg` is not required by the current implementation.

## Build and install

Use a Termux build environment with `termux-create-package`. From the project root, build the package directly with `termux-create-package ./packaging/grab.yaml`. Then install the generated `grab-cli_*.deb` with `apt install ./grab-cli_*.deb`.

## Quick start

```bash
grab 'https://example.org/file.zip'
grab --video 'https://example.org/video.mp4'
grab --force-direct --video 'https://example.org/video?token=abc'
grab --page 'https://example.org/' --filename index.html
grab --discover 'https://example.org/'
grab --discover-match mp4 'https://example.org/gallery'
urlinspect 'https://example.org/redirect'
grab --inspect-url 'https://example.org/redirect'
grab --dry-run --archive 'https://example.org/archive.tar.xz'
grab --check
grab --logs
grab --errors
```

See [Usage](docs/USAGE.md), [Configuration](docs/CONFIGURATION.md), [Troubleshooting](docs/TROUBLESHOOTING.md), and [Architecture](docs/ARCHITECTURE.md). Man pages are provided as `man/grab.1` and `man/grabitui.1`.

## Destinations

Android internal storage is the primary root: `/storage/emulated/0`. The microSD root is configurable and has no device-specific default. Termux private storage is `$HOME`. Select storage with `--storage internal|sdcard|termux`, or use `--output` for an explicit directory. microSD is selectable only when configured as an absolute, existing, writable directory. Downloads require confirmation by default; `--yes` bypasses it for one invocation, and `[download] confirm=false` disables it globally. Type destinations default to `Download`, `Movies`, `Music`, `Pictures`, `Documents`, `Download/Pages`, `Download/Sites`, `Download/Scripts`, and `Download/Archives` respectively.

## Logs and configuration

Configuration: `~/.config/grab/grab.conf`. Run `grab --config` to create/edit the human-readable configuration file, or `grab --config-show` to inspect it. Logs default to `~/.local/state/grab/logs/`. Logs rotate at the configured size limit. If `termux-notification` is installed, GRAB sends useful success/failure notifications without making the command a dependency.

## Security and limitations

Downloaded scripts are never executed and files are not automatically extracted. URL discovery inspects one HTML page and does not recursively crawl linked pages. `--discover` lists HTML link attributes for explicit selection; `--discover-match EXT URL` also scans raw page source for absolute URLs ending in the requested extension and asks for confirmation separately for each match. Do not run scripts or open downloaded files without inspecting them. HTTP status and metadata do not prove content is safe. Direct `curl` downloads do not extract streaming platforms. For video/audio URLs not recognized as direct files, extraction depends on `yt-dlp` and the platform's permitted access. Use `--force-direct` with `--video` or `--audio` to skip `yt-dlp` and attempt a direct `curl` download, including for signed URLs without a recognizable extension. Website mirroring depends on `wget`, respects robots.txt, uses configured bounds, and cannot guarantee complete mirroring. TLS verification remains enabled by default.

## URL inspection\n\n`urlinspect URL` sends an HTTP HEAD request, follows HTTP/HTTPS redirects, and reports every redirect status and destination plus the final response status and selected headers. It does not read or save response bodies, download files, execute content, or open an external browser. `--json` emits structured output. HEAD-only inspection means servers that reject HEAD may return 403, 405, or 501; urlinspect reports that response rather than silently switching to GET. Loopback, private-network, and link-local destinations are allowed, including services such as `http://127.0.0.1:8080`. Use it only against destinations you intend to inspect.\n\n## Discovery workspace

The Textual Discovery workspace keeps the complete candidate set returned by `grab --discover-list`; the previous 200-candidate cutoff has been removed. Candidate extraction remains bounded by the existing 10 MiB HTML inspection limit. Use the category selector and URL search field to narrow the visible table without deleting or re-probing candidates. Select a row to view its details, inspect only that URL, or download it through the existing confirmation flow. The Page navigation tab can follow candidates classified as pages and keeps a back history. Discovery requests run asynchronously so the interface remains responsive. HTTP status inspection is on-demand and is never run in bulk.

## GRABITUI

The optional `grabitui` package provides a Textual frontend over `grab-cli`. It collects download type, storage root, URL, filename, and destination choices while leaving the actual download behavior in the CLI. Textual is a runtime dependency and must be installed in the target Python environment.

Install the `grabitui` package alongside `grab-cli`, then run `grabitui`.

## Testing

Run `tests/run-tests.sh`. Use ShellCheck when available. Local HTTP integration, actual package building, clean installation, and uninstall tests must be performed in a compatible Termux environment; results must not be inferred from syntax checks alone.

## Exit status

The CLI uses conventional nonzero statuses for usage, unavailable dependency, transfer, permission, and configuration failures. Exact curl status codes may be returned for transfer failures; inspect stderr and logs for details.

## Version and license

Versioning is maintained by SemVer Forge. License selection is pending maintainer approval; no license grant is implied by this source archive.
