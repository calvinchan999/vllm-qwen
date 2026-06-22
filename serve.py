"""
Simple HTTP server that serves chat.html and proxies API requests to vLLM.
Run: python serve.py
Then open: http://localhost:8080
"""
import http.server
import urllib.request
import urllib.error
import json
import os
import sys

VLLM_URL = "http://localhost:8000"
PORT = 8080
HOST = "0.0.0.0"

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))


class ProxyHandler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=SCRIPT_DIR, **kwargs)

    def do_GET(self):
        if self.path == "/" or self.path == "/chat.html":
            self.path = "/chat.html"
            return super().do_GET()
        if self.path.startswith("/api/"):
            return self.proxy("GET")
        return super().do_GET()

    def do_POST(self):
        if self.path.startswith("/api/"):
            return self.proxy("POST")
        return super().do_POST()

    def proxy(self, method):
        target = self.path.replace("/api", "", 1)
        url = f"{VLLM_URL}{target}"
        body = None
        if method == "POST":
            length = int(self.headers.get("Content-Length", 0))
            body = self.rfile.read(length)

        req = urllib.request.Request(url, data=body, method=method)
        req.add_header("Content-Type", "application/json")

        try:
            with urllib.request.urlopen(req) as resp:
                self.send_response(resp.status)
                self.send_header("Content-Type", resp.headers.get("Content-Type", "application/json"))
                self.send_header("Access-Control-Allow-Origin", "*")
                self.end_headers()
                self.wfile.write(resp.read())
        except urllib.error.HTTPError as e:
            self.send_response(e.code)
            self.send_header("Content-Type", "application/json")
            self.send_header("Access-Control-Allow-Origin", "*")
            self.end_headers()
            self.wfile.write(e.read())

    def do_OPTIONS(self):
        self.send_response(200)
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.end_headers()

    def log_message(self, fmt, *args):
        if "/api/" in str(args):
            print(f"[proxy] {args[0]}")


if __name__ == "__main__":
    print("=" * 50)
    print("  Qwen3 Chat UI")
    print(f"  http://localhost:{PORT}")
    print("=" * 50)
    print(f"  vLLM backend: {VLLM_URL}")
    print("  Press Ctrl+C to stop")
    print()

    server = http.server.ThreadingHTTPServer((HOST, PORT), ProxyHandler)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nStopped")
        server.shutdown()
        sys.exit(0)
