#!/usr/bin/env python3
"""Tacitus waitlist endpoint — stdlib only, zero dependencies.

POST /api/waitlist  {"email": "...", "tier": "sync|cloud|enterprise", "website": ""}
  -> {"ok": true}
Appends one JSON line per signup to DATA_FILE. The "website" field is a
honeypot: bots that fill it get a fake success and no write.

Runs on 127.0.0.1:8090 behind nginx; never exposed directly.
"""

import json
import re
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

HOST, PORT = "127.0.0.1", 8090
DATA_FILE = Path("/var/lib/tacitus-waitlist/waitlist.jsonl")
MAX_BODY = 4096
EMAIL_RE = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]{2,}$")
TIERS = {"sync", "cloud", "enterprise"}


class Handler(BaseHTTPRequestHandler):
    server_version = "tacitus-waitlist"

    def _reply(self, code: int, payload: dict) -> None:
        body = json.dumps(payload).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_POST(self) -> None:  # noqa: N802 (stdlib naming)
        if self.path != "/api/waitlist":
            return self._reply(404, {"ok": False, "error": "Not found."})
        length = int(self.headers.get("Content-Length") or 0)
        if length <= 0 or length > MAX_BODY:
            return self._reply(400, {"ok": False, "error": "Bad request."})
        try:
            data = json.loads(self.rfile.read(length))
        except (json.JSONDecodeError, UnicodeDecodeError):
            return self._reply(400, {"ok": False, "error": "Invalid JSON."})

        if data.get("website"):  # honeypot — pretend success, write nothing
            return self._reply(200, {"ok": True})

        email = str(data.get("email", "")).strip().lower()[:200]
        tier = str(data.get("tier", "")).strip()
        if not EMAIL_RE.match(email):
            return self._reply(400, {"ok": False, "error": "That doesn't look like an email."})
        if tier not in TIERS:
            return self._reply(400, {"ok": False, "error": "Unknown tier."})

        DATA_FILE.parent.mkdir(parents=True, exist_ok=True)
        line = json.dumps(
            {
                "ts": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
                "email": email,
                "tier": tier,
                "ip": self.headers.get("X-Real-IP", ""),
            }
        )
        with DATA_FILE.open("a", encoding="utf-8") as f:
            f.write(line + "\n")
        self._reply(200, {"ok": True})

    def log_message(self, fmt: str, *args) -> None:  # quiet: nginx has the access log
        pass


if __name__ == "__main__":
    ThreadingHTTPServer((HOST, PORT), Handler).serve_forever()
