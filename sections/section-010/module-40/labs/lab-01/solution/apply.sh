#!/usr/bin/env bash
# Reference solution. It runs the learner's commands as the student user
# (as_student), so files and containers look as if the learner made them.
set -euo pipefail
[[ "$(cat /etc/astrona-lab-name 2>/dev/null)" == "ats-140-lab-010-04-01" ]] || { echo 'Refusing to run outside the lab VM ats-140-lab-010-04-01' >&2; exit 1; }
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/bootstrap/helpers.sh"
as_student bash -s <<'SOLVE'
cd site-140-0401
cat > Dockerfile <<'EOF'
FROM node:26.14.0-alpine AS build
WORKDIR /src
COPY . .
RUN node build.js

FROM nginx:1.30.8-alpine
COPY --from=build /src/dist/ /usr/share/nginx/html/
EOF
docker build -q -t site-140-0401:2.0 .
docker run -d --name site-140-0401 -p 8084:80 site-140-0401:2.0
SOLVE
