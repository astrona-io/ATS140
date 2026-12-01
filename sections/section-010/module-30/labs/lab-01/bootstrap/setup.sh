#!/usr/bin/env bash
# Starting state of ats-140-lab-010-03-01. vm/install.sh runs this file inside the lab VM
# as the VM administrator user, from /opt/astrona-lab.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/helpers.sh"
prepare_vm
install_docker
preload node:26.14.0-alpine
# The application, the cache-unfriendly Dockerfile and the junk.
student_file api-140-0301/package.json <<'EOF'
{
  "name": "api-140-0301",
  "version": "1.0.0",
  "private": true,
  "scripts": {
    "start": "node server.js"
  }
}
EOF
student_file api-140-0301/prepare.js <<'EOF'
// Stands in for a slow dependency install: it reads package.json and
// writes deps.txt. A real project would run `npm ci` here.
const fs = require('fs');
const pkg = JSON.parse(fs.readFileSync('package.json', 'utf8'));
const until = Date.now() + 5000;
while (Date.now() < until) {} // five seconds of "work"
fs.writeFileSync('deps.txt', `prepared ${pkg.name}@${pkg.version}\n`);
console.log('prepared', pkg.name);
EOF
student_file api-140-0301/server.js <<'EOF'
const http = require('http');
const fs = require('fs');
const deps = fs.readFileSync('deps.txt', 'utf8').trim();
http.createServer((req, res) => {
  res.end(`api-140-0301 is up (${deps})\n`);
}).listen(3000, () => console.log('Listening on port 3000'));
EOF
student_file api-140-0301/Dockerfile <<'EOF'
FROM node:26.14.0-alpine
WORKDIR /app
COPY . .
RUN node prepare.js
EXPOSE 3000
CMD ["node", "server.js"]
EOF
student_file api-140-0301/.env <<'EOF'
API_TOKEN=do-not-ship-this
EOF
student_file api-140-0301/logs/app.log <<'EOF'
old log
EOF
student_file api-140-0301/node_modules/left-pad/index.js <<'EOF'
module.exports = 1
EOF
