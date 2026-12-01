#!/usr/bin/env bash
# Starting state of ats-140-lab-010-04-01. vm/install.sh runs this file inside the lab VM
# as the VM administrator user, from /opt/astrona-lab.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/helpers.sh"
prepare_vm
install_docker
preload node:26.14.0-alpine nginx:1.30.8-alpine
# The site with its single-stage Dockerfile, built once as 1.0.
student_file site-140-0401/Dockerfile <<'EOF'
FROM node:26.14.0-alpine
WORKDIR /src
COPY . .
RUN node build.js
EXPOSE 8080
CMD ["node", "serve.js"]
EOF
student_file site-140-0401/build.js <<'EOF'
// A tiny static site generator: turns every pages/*.txt file into a
// section of dist/index.html.
const fs = require('fs');
const pages = fs.readdirSync('pages').filter((f) => f.endsWith('.txt')).sort();
const sections = pages.map((f) => {
  const [title, ...body] = fs.readFileSync(`pages/${f}`, 'utf8').trim().split('\n');
  return `<section><h2>${title}</h2><p>${body.join(' ')}</p></section>`;
});
fs.mkdirSync('dist', { recursive: true });
fs.writeFileSync('dist/index.html',
  `<!doctype html><html><head><title>site-140-0401</title></head><body>` +
  `<h1>site-140-0401</h1>${sections.join('')}` +
  `<footer>Built by build.js with Node.js ${process.version}</footer></body></html>\n`);
console.log(`built dist/index.html from ${pages.length} pages`);
EOF
student_file site-140-0401/serve.js <<'EOF'
// Serves dist/ on port 8080. Only the single-stage image needs it.
const http = require('http');
const fs = require('fs');
http.createServer((req, res) => {
  res.setHeader('Content-Type', 'text/html');
  res.end(fs.readFileSync('dist/index.html'));
}).listen(8080, () => console.log('Listening on port 8080'));
EOF
student_file site-140-0401/pages/01-welcome.txt <<'EOF'
Welcome
This site is built in one stage and served in another.
EOF
student_file site-140-0401/pages/02-why.txt <<'EOF'
Why multi-stage
The build tools stay in the build stage. The final image holds only the result.
EOF
retry as_student docker build -q -t site-140-0401:1.0 site-140-0401 >/dev/null
