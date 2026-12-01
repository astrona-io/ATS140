---
title: Common Mistakes
order: 2
summary: What the checks reject and how to fix it.
---

# Common Mistakes

**Only adding `.dockerignore`.** The image is clean, but `COPY . .` still comes before `RUN node prepare.js`, so a change to `server.js` runs the slow step again. The check `cache-order` fails. Reorder the Dockerfile too.

**`RUN rm -rf .env logs node_modules`.** The files stay in the `COPY` layer. Keep them out of the context with `.dockerignore`.

**Ignoring `prepare.js` or `package.json`.** The first `COPY` names them, and the build fails with `not found`. Ignore only `node_modules`, `.env` and `logs`.

**Building as `api-140-0301:1.0` or without a tag.** The check `image-clean` looks at `api-140-0301:2.0`.

**Naming the file `dockerignore` or putting it in a subfolder.** The CLI reads only `.dockerignore` in the root of the build context.
