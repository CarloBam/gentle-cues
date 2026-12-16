"""Desktop preview of the Flutter web build. Only serves packaged files on loopback."""
import mimetypes
import sys
import webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import unquote, urlsplit
from zipfile import ZipFile

archive = ZipFile(Path(sys.argv[0]))
pages = set(archive.namelist()) - {"__main__.py"}
kinds = {".wasm": "application/wasm", ".js": "text/javascript", ".html": "text/html; charset=utf-8",
         ".otf": "font/otf", ".ttf": "font/ttf", ".json": "application/json"}

class Page(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.headers.get("Host") != f"127.0.0.1:{self.server.server_port}":
            return self.send_error(400)
        key = unquote(urlsplit(self.path).path).lstrip("/") or "index.html"
        if key not in pages:
            return self.send_error(404)
        content = archive.read(key)
        self.send_response(200)
        kind = kinds.get(Path(key).suffix, mimetypes.guess_type(key)[0] or "application/octet-stream")
        self.send_header("Content-Type", kind)
        self.send_header("Content-Length", str(len(content)))
        self.send_header("Cache-Control", "no-cache")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.end_headers()
        try:
            self.wfile.write(content)
        except (ConnectionResetError, BrokenPipeError, ConnectionAbortedError):
            pass

    def log_message(self, *args):
        pass

try:
    server = ThreadingHTTPServer(("127.0.0.1", 39214), Page)
except OSError:
    server = ThreadingHTTPServer(("127.0.0.1", 0), Page)
with server:
    url = f"http://127.0.0.1:{server.server_port}/"
    print("Gentle Cues is ready at", url, flush=True)
    print("Keep this window open while you explore. Close it when you finish.", flush=True)
    if "--no-browser" not in sys.argv:
        webbrowser.open_new_tab(url)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
