#!/usr/bin/env python3
"""Local HTTP tests for urlinspect; all requests stay on loopback."""

import json
import pathlib
import subprocess
import sys
import threading
from http.server import BaseHTTPRequestHandler, HTTPServer

ROOT = pathlib.Path(__file__).resolve().parents[1]
MODULE = ROOT / "lib" / "grab"
sys.path.insert(0, str(MODULE))

from urlinspect import inspect_url


class Handler(BaseHTTPRequestHandler):
    def do_HEAD(self):
        if self.path == "/start":
            self.send_response(302)
            self.send_header("Location", "/middle")
            self.end_headers()
        elif self.path == "/middle":
            self.send_response(301)
            self.send_header("Location", "/final")
            self.end_headers()
        elif self.path == "/final":
            self.send_response(200)
            self.send_header("Content-Type", "application/octet-stream")
            self.send_header("Content-Length", "1234")
            self.end_headers()
        elif self.path == "/missing":
            self.send_response(404)
            self.end_headers()
        else:
            self.send_response(403)
            self.end_headers()

    def log_message(self, *_args):
        pass


server = HTTPServer(("127.0.0.1", 0), Handler)
thread = threading.Thread(target=server.serve_forever, daemon=True)
thread.start()
base = f"http://127.0.0.1:{server.server_port}"

try:
    redirected = inspect_url(base + "/start")
    assert redirected.status == 200, redirected
    assert len(redirected.redirects) == 2, redirected.redirects
    assert [hop.status for hop in redirected.redirects] == [302, 301]
    assert redirected.final_url == base + "/final"
    assert redirected.headers["content-length"] == "1234"

    missing = inspect_url(base + "/missing")
    assert missing.status == 404, missing

    forbidden = inspect_url(base + "/forbidden")
    assert forbidden.status == 403, forbidden

    invalid = subprocess.run(
        [sys.executable, str(ROOT / "bin" / "urlinspect"), "file:///etc/passwd"],
        text=True,
        capture_output=True,
    )
    assert invalid.returncode == 2, (invalid.returncode, invalid.stderr)

    json_result = subprocess.run(
        [sys.executable, str(ROOT / "bin" / "urlinspect"), "--json", base + "/missing"],
        text=True,
        capture_output=True,
        check=True,
    )
    assert json.loads(json_result.stdout)["status"] == 404

    source_cli_result = subprocess.run(
        ["bash", str(ROOT / "bin" / "grab"), "--inspect-url", base + "/missing"],
        text=True,
        capture_output=True,
    )
    assert source_cli_result.returncode == 0, (
        source_cli_result.returncode, source_cli_result.stdout, source_cli_result.stderr
    )
    assert "404" in source_cli_result.stdout, source_cli_result.stdout
finally:
    server.shutdown()
    server.server_close()

print("PASS urlinspect redirect chain, HTTP errors, loopback access, and JSON output")
