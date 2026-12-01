#!/usr/bin/env bash
# Reference solution. It runs the learner's commands as the student user
# (as_student), so files and containers look as if the learner made them.
set -euo pipefail
[[ "$(cat /etc/astrona-lab-name 2>/dev/null)" == "ats-140-lab-010-03-01" ]] || { echo 'Refusing to run outside the lab VM ats-140-lab-010-03-01' >&2; exit 1; }
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/bootstrap/helpers.sh"
as_student bash -s <<'SOLVE'
cd api-140-0301
printf 'node_modules\n.env\nlogs\n' > .dockerignore
cat > Dockerfile <<'EOF'
FROM node:26.14.0-alpine
WORKDIR /app
COPY package.json prepare.js ./
RUN node prepare.js
COPY . .
EXPOSE 3000
CMD ["node", "server.js"]
EOF
docker build -q -t api-140-0301:2.0 .
SOLVE
