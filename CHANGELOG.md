# Changelog

All notable changes to GRAB are documented here.

## [Unreleased]

- Added explicit storage roots for Android internal storage, configurable microSD storage, and Termux private storage.
- Made Android internal storage the default destination root.
- Added `--storage`, `--internal-storage`, `--sdcard`, and `--termux-storage`.
- Replaced the documented configuration format with a plain human-editable key=value/section format.
- Added `grab --config` to create/edit the configuration file and `grab --config-show` to inspect effective settings.
- Added optional, best-effort `termux-notification` integration for download, media, and site-mirror completion/failure events.
- Added configuration documentation for Android storage roots and the configurable microSD mount path.
- Split the package identity into `grab-cli` and added the `grabitui` curses frontend package.
- Added `docs/GRABITUI.md` documenting the frontend boundary.
