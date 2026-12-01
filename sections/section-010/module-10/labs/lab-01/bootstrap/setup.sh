#!/usr/bin/env bash
# Starting state of ats-140-lab-010-01-01. vm/install.sh runs this file inside the lab VM
# as the VM administrator user, from /opt/astrona-lab.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/helpers.sh"
prepare_vm
install_docker
preload python:3.14.10-slim
# The application to package; the learner writes the Dockerfile.
student_file quote-140-0101/app.py <<'EOF'
"""A tiny web app: answers every GET request with a greeting and a quote."""
import os
from http.server import BaseHTTPRequestHandler, HTTPServer

GREETING = os.environ.get('GREETING', 'Hello')
QUOTE = 'Build once, run anywhere.'


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        body = f'{GREETING}: {QUOTE}\n'.encode()
        self.send_response(200)
        self.send_header('Content-Type', 'text/plain')
        self.end_headers()
        self.wfile.write(body)


if __name__ == '__main__':
    print('Listening on port 8000', flush=True)
    HTTPServer(('', 8000), Handler).serve_forever()
EOF
