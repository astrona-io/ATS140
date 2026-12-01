---
title: Why Each Step Works
order: 1
summary: How the ignore file and the new order change the build context and the cache.
---

# Why Each Step Works

**The `.dockerignore` file.** The Docker CLI reads it before it sends the build context. `node_modules`, `.env` and `logs` never reach Docker Engine, so `COPY . .` cannot copy them. The check `dockerignore` reads the file, and the check `image-clean` lists `/app` in `api-140-0301:2.0`.

**Copying `package.json` and `prepare.js` first.** BuildKit caches a `COPY` step by a checksum of the copied files. The first `COPY` now copies only the two files the slow step reads, so a change to `server.js` does not change its key.

**`RUN node prepare.js` before `COPY . .`.** The key of a step includes its parent layer. The `RUN` step's parent is now the small `COPY`, which stays cached, so the `RUN` step stays cached too. Only the final `COPY . .` sees the changed file.

**How the check tests the order.** The check `cache-order` copies your folder to a temporary folder, builds it, appends a comment to the copy of `server.js`, and builds again. It passes when the second build marks the `RUN node prepare.js` step `CACHED`. It then removes its test image.
