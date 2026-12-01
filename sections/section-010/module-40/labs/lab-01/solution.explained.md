---
title: Why Each Step Works
order: 1
summary: Why the second stage is small, and how the checks measure it.
---

# Why Each Step Works

**`FROM node:26.14.0-alpine AS build`.** The first stage has Node.js, so `node build.js` can run. Naming it `build` lets a later stage refer to it.

**`FROM nginx:1.30.8-alpine`.** A second `FROM` starts a new stage with none of the layers of the first. Only this last stage becomes `site-140-0401:2.0`, so Node.js and the source never reach it.

**`COPY --from=build /src/dist/ /usr/share/nginx/html/`.** It copies the contents of the generated folder from the build stage into the folder that nginx serves. The check `multi-stage-image` compares `.Size` of both images and runs `command -v node` in the new one; it passes when the new image is less than half the size and has no `node`.

**No `CMD` or `EXPOSE`.** The nginx image already has a `CMD` that starts nginx on port 80. `-p 8084:80` publishes it, and the check `site-served` reads the page on host port 8084 and checks that the container runs `site-140-0401:2.0`.
