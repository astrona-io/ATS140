# Fix A Slow And Leaky Dockerfile

You are logged in to an Ubuntu 24.04 machine as `student`. Docker Engine runs, the image `node:26.14.0-alpine` is already pulled, and `/home/student/api-140-0301/` holds a Node.js application with a Dockerfile. `prepare.js` stands in for a slow dependency install: it needs only `package.json` and itself and writes `deps.txt`. The current Dockerfile runs it again after every code change and copies `.env`, `logs/` and `node_modules/` into the image.

1. Add a `.dockerignore` file to `/home/student/api-140-0301/` that keeps `node_modules`, `.env` and `logs` out of the build context.
2. Change the Dockerfile so that a change to `server.js` alone does not run `RUN node prepare.js` again: the step must come out `CACHED` on the rebuild.
3. Build the image `api-140-0301:2.0` from the folder. Its `/app` must hold `server.js` and `deps.txt`, and must not hold `.env`, `logs` or `node_modules`.

You are done when a rebuild after an edit of `server.js` shows `RUN node prepare.js` as `CACHED`, and `api-140-0301:2.0` holds no `.env`.

Do not change `package.json`, `prepare.js` or `server.js`, and keep the base image `node:26.14.0-alpine`.
