# Changelog

## [1.3.0]

### Features

- notify rejected HTML responses (f449865e)
- add grabitui package metadata (7ce74721)
- add grabitui curses frontend (1ae7a630)
- name the CLI package grab-cli (c7b829ce)
- package optional notification module (f3ddca67)
- document storage choices and notifications (77279a31)
- add selectable storage roots and config editor (dd79be6f)
- notify site mirror completion (b9ce2a34)
- notify media operations (34aef2a2)
- notify download completion and failure (362e143e)
- load notification integration (c79536ef)
- add optional Termux notifications (d7330273)
- make storage roots selectable (1ecbd6c8)
- add editable storage configuration (b5b71427)

### Fixes

- make media notification informative (61d90814)
- correct CLI package install example (653f73eb)
- restore terminal around config editor (bc6aa7a1)
- match package maintainer metadata format (d7741cb2)
- expand ${HOME} safely in config paths (1aa34110)
- correct notification package test path (7b699e5f)
- correct storage help and diagnostics (6ef460cf)

### Performance

- improve project performance (af4b0ec5)

### Documentation

- use direct Android storage paths (307be46b)
- add storage selection examples (0d89939f)
- document storage selection (895e91dd)
- update man page for storage and config (fb7e02f4)
- document grabitui frontend (2fc12b3f)
- record grabitui package foundation (5afbf30f)
- add grabitui usage (9f9d438b)
- update CLI package name (8a9802b1)
- add changelog (519d9fa4)
- update storage and configuration behavior (14573579)
- document storage roots and config editor (549724bd)
- make GRAB configuration human-readable (addc5d34)

### Maintenance

- cover grabitui package metadata (9184e046)
- run configuration coverage (2f8af791)
- cover human-readable configuration (31236621)
- include notification module in package checks (d64e9021)
- cover storage and config options (f9bbd82a)
- cover selectable storage destinations (33b0f09c)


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
