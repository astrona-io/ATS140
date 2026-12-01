#!/usr/bin/env bash
# Starting state of ats-140-lab-010-02-01. vm/install.sh runs this file inside the lab VM
# as the VM administrator user, from /opt/astrona-lab.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/helpers.sh"
prepare_vm
install_docker
preload nginx:1.30.8-alpine registry:3.1.2
# The lab registry asks for a login: builder / push-140-0201.
start_registry builder '$2b$10$zxum/cxZ1ANyXzIFgEDzy.MpZ64hp.yz.WygudY82WPmBt4dtNJ6K'
student_file notes-140-0201/Dockerfile <<'EOF'
FROM nginx:1.30.8-alpine
COPY index.html /usr/share/nginx/html/index.html
EOF
student_file notes-140-0201/index.html <<'EOF'
<!doctype html>
<html>
  <head><title>Team notes</title></head>
  <body>
    <h1>Team notes</h1>
    <p>Served from the image notes-140-0201.</p>
  </body>
</html>
EOF
