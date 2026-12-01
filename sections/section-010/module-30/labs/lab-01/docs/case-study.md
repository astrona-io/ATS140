---
title: Starting Environment
---
# Starting Environment

The lab is one Ubuntu 24.04 virtual machine. You are logged in as `student`, who runs `docker` without `sudo`. Docker Engine 29.10.1 runs, and the image `node:26.14.0-alpine` is already pulled. The folder `/home/student/api-140-0301/` holds `package.json`, `prepare.js`, `server.js`, a Dockerfile that copies everything before `RUN node prepare.js`, and three things that do not belong in an image: `.env` with an API token, `logs/app.log` and a local `node_modules/` folder. There is no `.dockerignore` and no image `api-140-0301` yet.
