---
title: "Guided Practice: Use The Build Cache And .dockerignore"
---
# Guided Practice: Use The Build Cache And .dockerignore

Work in the playground terminal. It is a shell inside an Ubuntu 24.04 virtual machine, logged in as `student`, who runs `docker` without `sudo`. Nothing here is graded, and you can break and retry as often as you like.

## Starting state

The image `node:26.14.0-alpine` is pulled, and the folder `~/api` holds the application, a Dockerfile that copies everything first, and files that do not belong in an image. Check it:

```sh
docker image ls node
ls -A ~/api
cat ~/api/Dockerfile
```

The folder holds `.env`, `Dockerfile`, `logs`, `node_modules`, `package.json`, `prepare.js` and `server.js`, and there is no `.dockerignore` yet. `prepare.js` takes five seconds, so you can see when it runs.

## Suggested exercises

1. Build `api:1.0` twice and compare the output. Then add a line to `server.js` and build again. Which steps ran?
2. List `/app` in the image and read `/app/.env` with `docker run --rm api:1.0`.
3. Change the Dockerfile so that `package.json` and `prepare.js` are copied before `RUN node prepare.js`, and the rest after it. Change `server.js` and check that the slow step stays `CACHED`.
4. Change `package.json` and build again. Which steps run now, and why?
5. Write a `.dockerignore` that leaves out `node_modules`, `.env` and `logs`. Compare the context size in the build output and list `/app` again.
6. Build once with `--no-cache` and compare the time.
7. Run the image with `-p 3000:3000`, request `http://localhost:3000/`, and clean up your containers and images.
