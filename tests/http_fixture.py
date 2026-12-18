#!/usr/bin/env python3
"""Tiny deterministic HTTP fixture used only by optional integration tests."""
from http.server import BaseHTTPRequestHandler, HTTPServer
import os

class Handler(BaseHTTPRequestHandler):
    def do_HEAD(self):
        if self.path == '/missing':
            self.send_response(404); self.end_headers(); return
        self.send_response(200)
        self.send_header('Content-Type', 'text/plain')
        self.send_header('Content-Length', '24')
        self.send_header('Content-Disposition', 'attachment; filename="fixture.txt"')
        self.end_headers()
    def do_GET(self):
        if self.path == '/large-unknown':
            self.protocol_version = "HTTP/1.1"
            self.send_response(200)
            self.send_header('Content-Type', 'text/html')
            self.send_header('Transfer-Encoding', 'chunked')
            self.end_headers()
            chunk = b'x' * 65536
            for _ in range(320):
                try:
                    self.wfile.write(("%x\r\n" % len(chunk)).encode('ascii') + chunk + b"\r\n")
                    self.wfile.flush()
                    import time
                    time.sleep(0.005)
                except (BrokenPipeError, ConnectionResetError):
                    break
            try:
                self.wfile.write(b"0\r\n\r\n")
            except (BrokenPipeError, ConnectionResetError):
                pass
            return
        if self.path == '/many':
            body = ("<!doctype html><html><body>" + "".join(
                f'<a href="/candidate-{number:04d}.zip">candidate {number}</a>'
                for number in range(1, 251)
            ) + "</body></html>").encode("utf-8")
            self.send_response(200)
            self.send_header('Content-Type', 'text/html; charset=utf-8')
            self.send_header('Content-Length', str(len(body)))
            self.end_headers(); self.wfile.write(body); return
        if self.path == '/page':
            port = self.server.server_address[1]
            body = f'''<!doctype html><html><body>
            <a href="file.zip">archive</a>
            <img src='/image.png'>
            <a href=../docs/readme.pdf>document</a>
            <a href="mailto:person@example.org">mail</a>
            <a href="javascript:void(0)">script</a>
            <a href="//cdn.example.org/video.mp4">video</a>
            <script>const sourceOnly = "http://127.0.0.1:{port}/source-only.zip?token=fixture";</script>
            </body></html>'''.encode('utf-8')
            self.send_response(200)
            self.send_header('Content-Type', 'text/html; charset=utf-8')
            self.send_header('Content-Length', str(len(body)))
            self.end_headers(); self.wfile.write(body); return
        if self.path == '/missing':
            self.send_response(404); self.send_header('Content-Type', 'text/plain'); self.end_headers(); self.wfile.write(b'not found'); return
        body = b'grab integration fixture\n'
        self.send_response(200)
        self.send_header('Content-Type', 'text/plain')
        self.send_header('Content-Length', str(len(body)))
        self.send_header('Content-Disposition', 'attachment; filename="fixture.txt"')
        self.end_headers(); self.wfile.write(body)
    def log_message(self, *_): pass

server = HTTPServer(('127.0.0.1', 0), Handler)
with open(os.environ['GRAB_TEST_PORT_FILE'], 'w', encoding='ascii') as f:
    f.write(str(server.server_address[1]))
server.serve_forever()
