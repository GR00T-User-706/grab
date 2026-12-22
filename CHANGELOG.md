# Changelog

## [1.7.1]

### Fixes

- install URL inspector with grab-cli (3fef6aea)

### Documentation

- record URL inspector packaging fix (55113635)

### Maintenance

- verify actual build and URL inspector layout (c1d2981f)
- generated new packages (7a062f90)


## [1.6.0]

### Features


- add discovery activity and flexible page following (2d837a14)
- build searchable discovery workspace (1550a1fc)
- show animated download activity indicator (3a56b15b)
- expose URL inspection through grab (b29ad49f)
- add selected-candidate URL inspection screen (db08fcde)
- add standalone command entry point (1b821000)
- add HTTP redirect inspection engine (6476ab2a)
- match source URLs and confirm each result (5c15d030)

### Fixes

- correct GrabitUI test runner output (7b917a5c)
- print clean GrabitUI test result lines (818baa16)
- match actual package metadata and output (f96ffd38)
- run URL inspector from source checkout (079baf50)
- distinguish source and installed module layouts (b0215ece)
- correct discovery delimiter and newline escapes (bc64576d)
- correct discovery delimiter and newline escapes (070938ad)
- clean up cancelled discovery subprocesses (44cde83c)
- retain candidates beyond 200 (e643065e)
- place discovery panels inside tabs (fe382089)
- correct URL inspection error newlines (24f08111)
- correct urlinspect architecture formatting (3b190367)
- correct urlinspect quick-start formatting (e40534fc)
- repair urlinspect test runner insertion (10e0efdb)
- bound live download output buffer (f065993a)
- stop remaining download child processes on cancel (ac9dc473)
- initialize diagnostics before Textual imports (6f1c831a)
- run downloads asynchronously and log Python errors (2ac32649)
- write clean log records and reject symlink cleanup (7bdfb546)

### Documentation


- record source layout and test corrections (551c9bb6)
- describe uncapped candidate results (669b6577)
- describe uncapped candidate results (47e0b271)
- describe uncapped candidate results (36ad5778)
- record TUI activity indicator (6c89d12e)
- record CLI and TUI URL inspector integration (9f77e9a9)
- document grab URL inspection option (7724018b)
- record urlinspect Python utility (a1cd42ad)
- define Python URL inspector boundary (d9139c82)
- document standalone HTTP URL inspector (1fa9a8d6)
- record GrabitUI responsiveness fix (2f568fba)
- document cancellation and error log paths (55a010ba)
- document async downloads and Python diagnostics (408ed753)

### Maintenance


- verify the root `build.sh` and installed URL inspector package layout
- cover URL inspection from source checkout (4fe79b64)
- verify results exceed 200 candidates (a3491d31)
- add 250-candidate fixture (8f07fa74)
- assert animated download indicator (eb25b6cd)
- cover URL inspector worker integration (2c72ff5d)
- assert urlinspect package files and runtime (61a8da95)
- include Python URL inspection regression tests (20c68638)
- package standalone Python inspector (12ceb33f)
- cover redirects and HTTP response statuses (121fbf8c)
- run async download regression checks (dc6fa8ec)
- guard asynchronous download behavior (acb48c65)
- version 1.5.0 (b66b4fe7)


## [Unreleased]

### Features

- add standalone Python urlinspect utility for HEAD-only redirect-chain and HTTP status inspection
- permit inspection of loopback, private-network, and link-local HTTP/HTTPS destinations
- expose URL inspection through `grab --inspect-url` and the selected-candidate GrabitUI action
- add an animated download activity indicator without inventing transfer percentages

- scan page source for extension-matched URLs and confirm/log each candidate independently

### Discovery workspace

- remove the fixed 200-candidate discovery cutoff while retaining the 10 MiB source-page limit\n- replace the single-candidate dropdown with a searchable, category-filtered DataTable workspace
- add Candidates, Page navigation, and Selected candidate tabs
- retain the complete discovered candidate set while filtering visible rows
- add selected-page navigation with breadcrumb and back history
- run discovery fetches asynchronously and keep URL inspection on-demand for the selected candidate

### Fixes

- distinguish source-checkout shell modules from the new `lib/grab/` Python package directory
- match package metadata assertions to the repository's existing folded Maintainer field
- allow `grab --inspect-url` to use the repository-local `bin/urlinspect` helper before package installation
- install the `urlinspect` launcher and Python module in the `grab-cli` package

## [1.5.0]

### Features

- require confirmation and preserve dry-run safety (cbef17e2)
- add opt-in URL discovery and confirmation (78edff88)
- replace curses frontend with Textual UI (8b5ebe4a)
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

- initialize discovery storage selector (1e189779)
- block unavailable configured microSD defaults (12358973)
- report transfer and media completion failures (d8064cf8)
- validate microSD and honor configured TUI defaults (68045d32)
- enforce HTML size limit during transfer (e022c443)
- allow editing malformed configuration (fff07d02)
- resolve source and installed VERSION paths (9b837aad)
- restore URL parser source integrity (112cf92c)
- recognize user section keys (33de3fe1)
- avoid Textual screen title collision (84d7e3cf)
- quote comment delimiter patterns (1c8f6a18)
- use valid Textual CSS margins (842080f4)
- require a configured microSD default (b65cf7af)
- avoid stale fallback version (cd163088)
- identify Textual runtime correctly (58674050)
- delegate configuration editing to grab-cli (49e5ce6a)
- remove device-specific storage identifiers (1b771cd3)
- remove device-specific storage identifiers (c3fde855)
- remove device-specific storage identifiers (07dbb663)
- remove device-specific storage identifiers (f4da92f2)
- remove device-specific storage identifiers (3cc29828)
- remove device-specific storage identifiers (8e2ac9f8)
- remove device-specific storage identifiers (6f51ec98)
- remove device-specific storage identifiers (284b1f31)
- reject unconfigured removable storage (bd1f7945)
- remove device-specific storage defaults (67ea34eb)
- remove device-specific storage defaults (ba588d10)
- fixed a build file conflict issue in the metadata file. (22d319a6)
- make media notification informative (61d90814)
- correct CLI package install example (653f73eb)
- restore terminal around config editor (bc6aa7a1)
- match package maintainer metadata format (d7741cb2)
- expand ${HOME} safely in config paths (1aa34110)
- correct notification package test path (7b699e5f)
- correct storage help and diagnostics (6ef460cf)

### Documentation

- remove hardcoded project versions (4ee89424)
- add atomic commit discipline for coding agents (e2f356af)
- document both command man pages (c83ae11c)
- add grabitui man page (0e82a1e0)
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

- updated and synced version numbers across repo (2cf82fbb)
- validate Python frontend syntax (47e6b44f)
- compare version output with VERSION (beda39c1)
- cover unconfigured removable storage (5b66ba68)
- added a build script; svf: version maintenance (fb119af8)
- cover grabitui package metadata (9184e046)
- run configuration coverage (2f8af791)
- cover human-readable configuration (31236621)
- include notification module in package checks (d64e9021)
- cover storage and config options (f9bbd82a)
- cover selectable storage destinations (33b0f09c)


## [1.4.0]

### Features

- replace curses frontend with Textual UI (8b5ebe4a)

### Fixes

- require a configured microSD default (b65cf7af)
- avoid stale fallback version (cd163088)
- identify Textual runtime correctly (58674050)
- delegate configuration editing to grab-cli (49e5ce6a)
- remove device-specific storage identifiers (1b771cd3)
- remove device-specific storage identifiers (c3fde855)
- remove device-specific storage identifiers (07dbb663)
- remove device-specific storage identifiers (f4da92f2)
- remove device-specific storage identifiers (3cc29828)
- remove device-specific storage identifiers (8e2ac9f8)
- remove device-specific storage identifiers (6f51ec98)
- remove device-specific storage identifiers (284b1f31)
- reject unconfigured removable storage (bd1f7945)
- remove device-specific storage defaults (67ea34eb)
- remove device-specific storage defaults (ba588d10)
- fixed a build file conflict issue in the metadata file. (22d319a6)

### Documentation

- document both command man pages (c83ae11c)
- add grabitui man page (0e82a1e0)

### Maintenance

- validate Python frontend syntax (47e6b44f)
- compare version output with VERSION (beda39c1)
- cover unconfigured removable storage (5b66ba68)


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
## [Unreleased]

### Maintenance

- initialize SemVer Forge project configuration (0f3c6cd2)

### Other Changes

- fix(logging.sh):fixed a bug that made every entry line connected directly to the previous. (f0aab9e2)


## [1.2.1]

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

### Features

- add opt-in single-page URL discovery with candidate selection and a separate download confirmation
- add a GRABITUI Discovery screen backed by the CLI discovery interface

### Fixes

- keep GrabitUI responsive during downloads by running grab-cli asynchronously
- stream download output in the progress screen and support process-group cancellation

### Diagnostics

- write GrabitUI Python exceptions to a dedicated owner-only log file


- Added explicit storage roots for Android internal storage, configurable microSD storage, and Termux private storage.
- Made Android internal storage the default destination root.
- Added `--storage`, `--internal-storage`, `--sdcard`, and `--termux-storage`.
- Replaced the documented configuration format with a plain human-editable key=value/section format.
- Added `grab --config` to create/edit the configuration file and `grab --config-show` to inspect effective settings.
- Added optional, best-effort `termux-notification` integration for download, media, and site-mirror completion/failure events.
- Added configuration documentation for Android storage roots and the configurable microSD mount path.
- Split the package identity into `grab-cli` and added the `grabitui` curses frontend package.
- Added `docs/GRABITUI.md` documenting the frontend boundary.

All notable changes to this project are documented in this file.
