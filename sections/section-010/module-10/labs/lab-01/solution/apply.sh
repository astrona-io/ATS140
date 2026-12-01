#!/usr/bin/env bash
# Reference solution. It runs the learner's commands as the student user
# (as_student), so files and containers look as if the learner made them.
set -euo pipefail
[[ "$(cat /etc/astrona-lab-name 2>/dev/null)" == "ats-140-lab-010-01-01" ]] || { echo 'Refusing to run outside the lab VM ats-140-lab-010-01-01' >&2; exit 1; }
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/bootstrap/helpers.sh"
as_student bash -s <<'SOLVE'
cd quote-140-0101
cat > Dockerfile <<'EOF'
FROM python:3.14.10-slim
WORKDIR /app
COPY app.py .
ENV GREETING="Hello from quote-140-0101"
EXPOSE 8000
CMD ["python", "app.py"]
EOF
docker build -q -t quote-140-0101:1.0 .
docker run -d --name quote-140-0101 -p 8081:8000 quote-140-0101:1.0
SOLVE
