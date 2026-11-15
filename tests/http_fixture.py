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
