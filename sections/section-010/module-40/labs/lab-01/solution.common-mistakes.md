---
title: Common Mistakes
order: 2
summary: What the checks reject and how to fix it.
---

# Common Mistakes

**`COPY --from=build /src /usr/share/nginx/html/`.** It copies the source and `dist/` as a folder, so nginx does not find `index.html` at the top, and the page shows the nginx default page. Copy `/src/dist/`.

**Keeping Node.js in the final stage.** A final stage `FROM node:26.14.0-alpine` that only copies `dist/` is as big as before and contains `node`. Serve the files with `nginx:1.30.8-alpine`.

**`-p 8084:8080`.** nginx listens on port 80 in the container, not on 8080 like `serve.js`. Use `-p 8084:80`.

**The container still runs the old image.** A container started before the rebuild keeps its image. Remove it with `docker rm -f site-140-0401` and run it again from `site-140-0401:2.0`.

**Removing `site-140-0401:1.0`.** The check compares the new image with it. If you removed it, rebuild it from the old Dockerfile shown in the case study.

**A stage name that does not match.** `COPY --from=builder` with `AS build` makes Docker look for an image called `builder` and fail. Use the same name in both places.
