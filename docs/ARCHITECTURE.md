# Architecture

`bin/grab` loads modules relative to its own installation path. `arguments.sh` dispatches operations; `config.sh` establishes validated settings; `destinations.sh` resolves storage; `filenames.sh` handles names and MIME hints; `http.sh` centralizes curl; `downloader.sh` owns temporary files and finalization; specialized modules handle media, pages, and website mirroring; `logging.sh` and `reporting.sh` provide diagnostics. No downloaded content is executed.


URL discovery lives in `lib/discover.sh`. It uses the shared curl download path to inspect one HTML document, extracts link and media URL attributes, resolves relative URLs, filters non-HTTP schemes, and classifies candidates. The CLI requires an explicit candidate selection and a separate confirmation before invoking the existing downloader. `--discover-list` exposes tab-separated results for the Textual frontend. Discovery does not recursively crawl pages or execute downloaded content.


The Textual Discovery workspace consumes the tab-separated `--discover-list` interface asynchronously. It retains the complete returned candidate mapping while applying category and text filters only to the visible DataTable rows. Candidate selection drives the details panel and the explicit inspect, download, and follow-page actions. Following a page performs a new single-page discovery request and records the prior page in navigation history. Candidate status checks are not performed in bulk; `urlinspect` is invoked only after an explicit selected-candidate inspection action.


`urlinspect` is a standalone Python utility. It issues HEAD requests only, records each HTTP redirect response and destination, and reports the final response without reading or saving a response body. It permits loopback, private-network, and link-local destinations so users can inspect services on their own devices and networks. It does not launch external browsers, execute content, or invoke the downloader. The Textual frontend can call this utility as a separate operation.
