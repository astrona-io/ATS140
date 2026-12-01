# Fix A Slow And Leaky Dockerfile — Solution

You solve this lab with a three-line `.dockerignore`, a reordered Dockerfile and one build. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

```sh
cd ~/api-140-0301
ls -1A
cat Dockerfile
```

```text
.env
Dockerfile
logs
node_modules
package.json
prepare.js
server.js
FROM node:26.14.0-alpine
WORKDIR /app
COPY . .
RUN node prepare.js
EXPOSE 3000
CMD ["node", "server.js"]
```

`COPY . .` copies every file, including `.env`, before the slow step. Any change to any file therefore runs `prepare.js` again.

## Step 2: write the ignore file (check `dockerignore`)

In `~/api-140-0301`, save this as `.dockerignore`:

```text
node_modules
.env
logs
```

## Step 3: reorder the Dockerfile (check `cache-order`)

Replace the content of `Dockerfile` with this:

```dockerfile
FROM node:26.14.0-alpine
WORKDIR /app
COPY package.json prepare.js ./
RUN node prepare.js
COPY . .
EXPOSE 3000
CMD ["node", "server.js"]
```

The slow step now depends only on `package.json` and `prepare.js`. The rest of the code is copied after it.

## Step 4: build and check (check `image-clean`)

Build it:

```sh
docker build -t api-140-0301:2.0 .
```

The first build runs `prepare.js` once. Then check the image:

```sh
docker run --rm api-140-0301:2.0 ls -A /app
```

```text
.dockerignore
Dockerfile
deps.txt
package.json
prepare.js
server.js
```

`.env`, `logs` and `node_modules` are gone. To see the cache hold, add a comment to `server.js` in a copy of the folder, or in place, and build again:

```sh
echo '// edit' >> server.js
docker build -t api-140-0301:2.0 .
```

```text
#7 [3/5] COPY package.json prepare.js ./
#7 CACHED

#8 [4/5] RUN node prepare.js
#8 CACHED

#9 [5/5] COPY . .
#9 DONE 0.0s
```

The output is shortened to the Dockerfile steps. Only the last `COPY` ran. The check `cache-order` does the same test in a copy of your folder, so the comment in `server.js` does no harm, but you can remove it again.

## Step 5: submit

Watch `astrona submit --watch` until every check is green, then stop it with Ctrl+C and grade for real:

```sh
astrona submit
```

`astrona submit` records the result and ends the attempt.
