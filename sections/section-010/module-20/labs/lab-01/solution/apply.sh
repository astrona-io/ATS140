#!/usr/bin/env bash
# Reference solution. It runs the learner's commands as the student user
# (as_student), so files and containers look as if the learner made them.
set -euo pipefail
[[ "$(cat /etc/astrona-lab-name 2>/dev/null)" == "ats-140-lab-010-02-01" ]] || { echo 'Refusing to run outside the lab VM ats-140-lab-010-02-01' >&2; exit 1; }
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/bootstrap/helpers.sh"
as_student bash -s <<'SOLVE'
echo push-140-0201 | docker login localhost:5000 -u builder --password-stdin
docker build -q -t notes-140-0201:1.0 notes-140-0201
docker tag notes-140-0201:1.0 localhost:5000/notes-140-0201:1.0
docker push -q localhost:5000/notes-140-0201:1.0
docker image rm notes-140-0201:1.0 localhost:5000/notes-140-0201:1.0
docker pull -q localhost:5000/notes-140-0201:1.0
docker run -d --name notes-140-0201 -p 8082:80 localhost:5000/notes-140-0201:1.0
SOLVE
