---
title: "Guided Practice: Make Images Smaller With Multi-Stage Builds"
---
# Guided Practice: Make Images Smaller With Multi-Stage Builds

Work in the playground terminal. It is a shell inside an Ubuntu 24.04 virtual machine, logged in as `student`, who runs `docker` without `sudo`. Nothing here is graded, and you can break and retry as often as you like.

## Starting state

The images `node:26.14.0-alpine`, `nginx:1.30.8-alpine` and `busybox:1.37.0` are pulled, and the folder `~/site` holds the site generator with a single-stage Dockerfile. Check it:

```sh
docker image ls
ls -1R ~/site
cat ~/site/Dockerfile
```

The folder holds `Dockerfile`, `build.js`, `serve.js` and two pages in `pages/`. Builds here use only the pulled images, so they work without the internet.

## Suggested exercises

1. Build the single-stage Dockerfile as `site:1.0`, list `/src` in the image and check the Node.js version in it.
2. Add `RUN rm -rf /src/pages /src/build.js` at the end, build `site:rm`, and compare its size with `site:1.0`.
3. Rewrite the Dockerfile as a multi-stage build with a `build` stage on Node.js and a final stage on nginx. Build `site:2.0` and compare the sizes with `docker image ls` and `docker image inspect --format '{{.Size}}'`.
4. Check that `site:2.0` has no `node`, run it with `-p 8080:80`, and request the page.
5. Add a page to `pages/`, rebuild, and watch which steps of which stage run again.
6. Build only the build stage with `--target build` and list its `/src/dist`.
7. Write a second final stage on `busybox:1.37.0` that serves the page with `httpd -f -p 8080 -h /www`, and compare its size with the nginx version. Clean up your containers and images when you are done.
