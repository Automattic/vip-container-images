"""Exercise each runtime listener with its own return socket and a 2 MiB origin response."""

import os
import socket
from http.client import HTTPConnection
from http.server import BaseHTTPRequestHandler
from socketserver import UnixStreamServer
from threading import Thread


class Origin(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Length", str(len(self.server.body)))
        self.end_headers()
        self.wfile.write(self.server.body)

    def log_message(self, *args):
        pass  # Unix socket clients have no IP address to log.


# Initialize the disposable socket volume, then exercise it as a non-root relay.
os.chown("/sockets", 0, os.getgid())
os.chmod("/sockets", 0o2770)
os.setgroups([])
os.setuid(65534)
os.umask(0o007)

for phase in ("client", "origin"):
    with UnixStreamServer(f"/sockets/return-{phase}.sock", Origin) as server:
        server.body = f"response from the {phase} return socket\n".encode().ljust(2 * 1024 * 1024, b".")
        Thread(target=server.serve_forever, daemon=True).start()
        try:
            with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as sock:
                sock.settimeout(10)
                sock.connect(f"/sockets/{phase}.sock")
                client = HTTPConnection("local.test")
                client.sock = sock
                client.request("GET", "/", headers={
                    "X-Client-Site-Id": "1",
                    f"X-WPVIP-EW-{phase}-Programs": "header:error",
                })
                with client.getresponse() as response:
                    assert response.status == 200, (phase, response.status)
                    assert response.getheader("x-smoke-worker") == "ran", f"{phase}: worker header missing"
                    assert response.read() == server.body, f"{phase}: origin body changed"
                print(f"{phase}: received worker header and 2 MiB origin body")
        finally:
            server.shutdown()
