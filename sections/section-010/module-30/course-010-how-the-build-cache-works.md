# How The Build Cache Works

Every `docker build` could run each instruction from scratch, but most builds change only a few files. BuildKit keeps the result of each step and reuses it when nothing that step depends on has changed. This stored work is the build cache. Knowing when it holds and when it breaks is the key to fast builds.

## The application

In the playground, the folder `~/api` holds a small Node.js application:

```sh
cd ~/api
ls -1A
```

```text
.env
Dockerfile
logs
node_modules
package.json
prepare.js
server.js
```

`server.js` is the web server. `prepare.js` stands in for a slow dependency install, such as `npm ci`: it reads `package.json`, waits five seconds and writes `deps.txt`. The other files do not belong in an image; the last part of this module deals with them. The Dockerfile reads:

```dockerfile
FROM node:26.14.0-alpine
WORKDIR /app
COPY . .
RUN node prepare.js
EXPOSE 3000
CMD ["node", "server.js"]
```

## The first build

Build it:

```sh
docker build -t api:1.0 .
```

```text
#5 [internal] load build context
#5 transferring context: 2.09kB done
#5 DONE 0.0s

#6 [2/4] WORKDIR /app
#6 CACHED

#7 [3/4] COPY . .
#7 DONE 0.0s

#8 [4/4] RUN node prepare.js
#8 5.131 prepared api
#8 DONE 5.3s
```

The output is shortened to the context and the Dockerfile steps. `COPY` and `RUN` say `DONE`: they ran. The `RUN` step took five seconds. `WORKDIR` says `CACHED` because an earlier build on this machine already created `/app` on the same base image.

## A rebuild without changes

Build again without changing anything:

```sh
docker build -t api:1.0 .
```

```text
#6 [3/4] COPY . .
#6 CACHED

#7 [2/4] WORKDIR /app
#7 CACHED

#8 [4/4] RUN node prepare.js
#8 CACHED
```

Every step says `CACHED`, and the build ends in about a second. BuildKit may print the cached steps out of order; the `[n/4]` numbers show the real order.

## How BuildKit decides

![Diagram: a change to a copied file breaks the cache at that COPY step, and every step after it runs again](images/cache-invalidation.svg)

For each step, BuildKit builds a cache key from three things: the parent layer, the instruction text, and for `COPY` a checksum of the copied files. If a stored result has the same key, BuildKit reuses it. The layers form a chain, so the key of each step includes everything before it. The drawing shows what that means: once one step misses the cache, every later step misses too.

Change one line of `server.js` and build again:

```sh
echo '// changed' >> server.js
docker build -t api:1.0 .
```

```text
#5 [internal] load build context
#5 transferring context: 1.36kB done
#5 DONE 0.0s

#6 [2/4] WORKDIR /app
#6 CACHED

#7 [3/4] COPY . .
#7 DONE 0.0s

#8 [4/4] RUN node prepare.js
#8 5.140 prepared api
#8 DONE 5.2s
```

`COPY . .` copied a changed file, so its key changed and it ran. `RUN node prepare.js` did not change, but its parent layer did, so it ran too, five seconds again. `prepare.js` does not even read `server.js`; BuildKit does not know what a command reads, it only follows the chain.

To ignore the cache on purpose, for example to get fresh results from a command, build with `docker build --no-cache`.

## Common pitfalls

> [!WARNING]
> - `RUN` steps are cached by their text, not by their result. A `RUN` that downloads "the latest" version stays cached and keeps the old download until something before it changes or you use `--no-cache`.
> - A cache hit needs the same parent. Changing `FROM` or an early instruction rebuilds everything after it.
> - The cache lives in one Docker Engine. Another machine builds from scratch the first time.
