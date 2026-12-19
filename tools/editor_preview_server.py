"""Dedicated preview server: `/` opens the scene layout editor, assets resolve from repo root."""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import os

ROOT = Path(__file__).resolve().parent.parent


class EditorPreviewHandler(SimpleHTTPRequestHandler):
    def do_GET(self):
        if self.path in ("/", "/?"):
            self.send_response(302)
            self.send_header("Location", "/tools/scene-layout-editor.html")
            self.end_headers()
            return
        super().do_GET()

    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()


handler = partial(EditorPreviewHandler, directory=str(ROOT))
PORT = int(os.environ.get("PORT", "4175"))
server = ThreadingHTTPServer(("0.0.0.0", PORT), handler)
print(f"Scene Layout Editor preview on port {PORT}", flush=True)
server.serve_forever()
