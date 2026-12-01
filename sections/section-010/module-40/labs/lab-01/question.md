# Shrink An Image With A Multi-Stage Build

You are logged in to an Ubuntu 24.04 machine as `student`. Docker Engine runs, the images `node:26.14.0-alpine` and `nginx:1.30.8-alpine` are already pulled, and `/home/student/site-140-0401/` holds a static site generator with a single-stage Dockerfile. The image `site-140-0401:1.0` was built from it and serves the site with Node.js. `node build.js` writes the finished site to `/src/dist/`.

1. Rewrite the Dockerfile in `/home/student/site-140-0401/` as a multi-stage build: generate the site with `node:26.14.0-alpine`, and serve only the generated files with `nginx:1.30.8-alpine`. Build it as `site-140-0401:2.0`. The image must be less than half the size of `site-140-0401:1.0` and must not contain `node`.
2. Run a container named `site-140-0401` from `site-140-0401:2.0` in the background, with container port 80 published on host port 8084.

You are done when `curl http://localhost:8084/` shows the generated page with the footer `Built by build.js with Node.js v26.14.0`.

Do not change `build.js` or the pages, do not remove `site-140-0401:1.0`, and use no other base images.
