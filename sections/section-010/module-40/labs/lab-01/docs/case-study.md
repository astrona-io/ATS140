---
title: Starting Environment
---
# Starting Environment

The lab is one Ubuntu 24.04 virtual machine. You are logged in as `student`, who runs `docker` without `sudo`. Docker Engine 29.10.1 runs, and the images `node:26.14.0-alpine` and `nginx:1.30.8-alpine` are already pulled. The folder `/home/student/site-140-0401/` holds `build.js`, `serve.js`, two pages in `pages/` and this single-stage Dockerfile:

```dockerfile
FROM node:26.14.0-alpine
WORKDIR /src
COPY . .
RUN node build.js
EXPOSE 8080
CMD ["node", "serve.js"]
```

The image `site-140-0401:1.0` was built from it, about 255 MB on disk. No container runs.
