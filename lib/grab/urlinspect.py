"""HTTP URL inspection without downloading response bodies or executing content."""

from __future__ import annotations

import argparse
import json
import sys
import urllib.error
import urllib.parse
import urllib.request
from dataclasses import asdict, dataclass, field
from typing import Any


@dataclass
class Redirect:
    status: int
    source: str
    destination: str


@dataclass
class Inspection:
    requested_url: str
    final_url: str
    status: int | None
    reason: str
    redirects: list[Redirect] = field(default_factory=list)
    headers: dict[str, str] = field(default_factory=dict)
    error: str | None = None
    method: str = "HEAD"

    def as_dict(self) -> dict[str, Any]:
        result = asdict(self)
        return result


class RecordingRedirectHandler(urllib.request.HTTPRedirectHandler):
    def __init__(self, max_redirections: int) -> None:
        super().__init__()
        self.max_redirections = max_redirections
        self.redirects: list[Redirect] = []

    def redirect_request(self, req, fp, code, msg, headers, newurl):
        parsed = urllib.parse.urlsplit(newurl)
        if parsed.scheme.lower() not in {"http", "https"} or not parsed.hostname:
            raise urllib.error.URLError(
                f"redirect rejected: only HTTP and HTTPS destinations are supported ({newurl})"
            )
        self.redirects.append(
            Redirect(status=int(code), source=req.full_url, destination=newurl)
        )
        return super().redirect_request(req, fp, code, msg, headers, newurl)


def inspect_url(url: str, timeout: float = 10.0, max_redirects: int = 10) -> Inspection:
    """Issue a HEAD request and report each redirect and the final response.

    No response body is read or saved. Private, loopback, and link-local
    destinations are intentionally permitted; the caller controls the target.
    """
    parsed = urllib.parse.urlsplit(url)
    if parsed.scheme.lower() not in {"http", "https"} or not parsed.hostname:
        raise ValueError("URL must be an absolute HTTP or HTTPS URL")

    redirects = RecordingRedirectHandler(max_redirects)
    opener = urllib.request.build_opener(redirects)
    request = urllib.request.Request(
        url,
        method="HEAD",
        headers={"User-Agent": "urlinspect/1.0", "Accept": "*/*"},
    )
    status = None
    reason = ""
    final_url = url
    response_headers: dict[str, str] = {}
    error = None

    try:
        response = opener.open(request, timeout=timeout)
    except urllib.error.HTTPError as exc:
        response = exc
    except (urllib.error.URLError, TimeoutError, OSError) as exc:
        response = None
        error = str(getattr(exc, "reason", exc))

    if response is not None:
        try:
            status = int(response.code)
            reason = str(getattr(response, "reason", "") or "")
            final_url = response.geturl()
            for key in ("Content-Type", "Content-Length", "Last-Modified", "ETag", "Server"):
                value = response.headers.get(key)
                if value is not None:
                    response_headers[key.lower()] = value
        finally:
            response.close()

    return Inspection(
        requested_url=url,
        final_url=final_url,
        status=status,
        reason=reason,
        redirects=redirects.redirects,
        headers=response_headers,
        error=error,
    )


def format_report(result: Inspection) -> str:
    lines = [f"URL INSPECTION: {result.requested_url}", f"Method: {result.method}"]
    for index, hop in enumerate(result.redirects, 1):
        lines.extend(
            [
                f"{index:02d}. HTTP {hop.status}",
                f"    From: {hop.source}",
                f"    To:   {hop.destination}",
            ]
        )
    if result.status is not None:
        lines.append(f"Final: HTTP {result.status} {result.reason}".rstrip())
        lines.append(f"URL:   {result.final_url}")
        for key, value in result.headers.items():
            lines.append(f"{key}: {value}")
    else:
        lines.append(f"Inspection failed: {result.error or 'no HTTP response'}")
    lines.append("No response body was downloaded or saved.")
    return "\n".join(lines)


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="urlinspect",
        description="Inspect HTTP/HTTPS response status and every redirect without downloading content.",
    )
    parser.add_argument("url", help="absolute HTTP or HTTPS URL to inspect")
    parser.add_argument("--timeout", type=float, default=10.0, help="per-request timeout in seconds (default: 10)")
    parser.add_argument("--max-redirects", type=int, default=10, help="maximum redirects to follow (default: 10)")
    parser.add_argument("--json", action="store_true", help="emit structured JSON")
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    if args.timeout <= 0:
        parser.error("--timeout must be greater than zero")
    if args.max_redirects < 0:
        parser.error("--max-redirects cannot be negative")
    try:
        result = inspect_url(args.url, args.timeout, args.max_redirects)
    except ValueError as exc:
        parser.error(str(exc))
    if args.json:
        print(json.dumps(result.as_dict(), indent=2))
    else:
        print(format_report(result))
    return 0 if result.status is not None else 1


if __name__ == "__main__":
    sys.exit(main())
