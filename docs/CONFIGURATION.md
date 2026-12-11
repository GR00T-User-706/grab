# Configuration

GRAB uses a plain, human-editable key=value configuration file at `~/.config/grab/grab.conf`. Run `grab --config` to create it when missing and open it in `$EDITOR`; use `grab --config-show` to inspect the effective values.

Android internal storage is the primary storage root:

- Internal: `/storage/emulated/0`
- microSD: configure an absolute path to an existing, writable directory; it need not be a block-device mount
- Termux private storage: `$HOME`

The microSD path is intentionally not hard-coded. Uncomment `sdcard=/path/to/XYZ` and replace the placeholder with an absolute path to a directory that currently exists and is writable. The directory does not have to be a block-device mount. GRAB rejects microSD selection unless all three conditions are true. The default storage is selected with `storage.default=primary`.

Downloads ask for confirmation by default. Set `[download] confirm=false` to disable it globally, or pass `--yes` to bypass confirmation for one CLI invocation.

Example:

```ini
[storage]
primary=/storage/emulated/0
# sdcard=/path/to/XYZ
termux=$HOME
default=primary

[download]
confirm=true

[destination]
generic=Download
video=Movies
script=Download/Scripts
```

Destination values are relative to the selected storage root unless they are absolute paths. `--output` always wins over configured destinations.

CLI storage selection:

```bash
grab --storage internal URL
grab --storage sdcard URL
grab --storage termux URL
grab --internal-storage URL
grab --sdcard URL
grab --termux-storage URL
```

CLI options override user configuration, which overrides built-in defaults.

GRAB optionally uses Android's `termux-notification` command for useful completion/failure notifications. Notifications are best-effort and never required for downloads to work.
