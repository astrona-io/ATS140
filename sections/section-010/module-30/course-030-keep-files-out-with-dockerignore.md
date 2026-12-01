# Keep Files Out With .dockerignore

`COPY . .` copies everything in the build context, not only your code. In `~/api` that includes a file with an API token, old logs and a local `node_modules` folder. Anyone who pulls the image can read them. This part shows what ended up in the image and how a `.dockerignore` file keeps it out.

## What COPY . . copied

List the folder inside the image `api:1.0` from the first part, and read one of the files:

```sh
docker run --rm api:1.0 ls -A /app
docker run --rm api:1.0 cat /app/.env
```

```text
.env
Dockerfile
deps.txt
logs
node_modules
package.json
prepare.js
server.js
API_TOKEN=do-not-ship-this
```

The token is in the image. `.env` holds settings for your own machine, `logs` holds old output, and `node_modules` holds packages installed for your machine, which may not even work on Alpine Linux. None of them belongs in the image.

Deleting them with `RUN rm` in a later step does not help. The files stay in the `COPY` layer, and anyone can extract that layer from the image. They must not reach the build at all.

## The .dockerignore file

![Diagram: docker build reads .dockerignore first and sends only the remaining files of the folder as the build context](images/build-context-dockerignore.svg)

Before the CLI sends the build context, it reads a file named `.dockerignore` in the root of the context. Every path that matches a line in it is left out. Docker Engine never receives those files, so no `COPY` can copy them, and a change to them cannot break the cache.

In `~/api`, save this as `.dockerignore`:

```text
node_modules
.env
logs
```

Each line is a pattern relative to the context root. A line names a file or a folder; a folder is left out with everything in it. Patterns can use wildcards, such as `*.log` or `**/*.tmp`, and a line that starts with `#` is a comment.

## Build with the ignore file

Build again:

```sh
docker build -t api:2.0 .
```

```text
#3 [internal] load .dockerignore
#3 transferring context: 135B done
#3 DONE 0.0s

#4 [internal] load build context
#4 transferring context: 691B done
#4 DONE 0.0s
```

The output is shortened to the two `[internal]` steps that changed. `load .dockerignore` now transfers the file, and the build context is smaller. List the image:

```sh
docker run --rm api:2.0 ls -A /app
```

```text
.dockerignore
Dockerfile
deps.txt
package.json
prepare.js
server.js
```

`.env`, `logs` and `node_modules` are gone. `deps.txt` was made by `prepare.js` during the build. `Dockerfile` and `.dockerignore` are still copied; they hold no secrets, and you can add them to `.dockerignore` too if you want a cleaner image.

The ignore file also helps the cache. A log file that changes on every run of your application would break the cache of `COPY . .` each time. Once `logs` is ignored, it no longer counts. Remove your test images with `docker image rm api:1.0 api:2.0` when you are done.

You can now order a Dockerfile for the cache and keep unwanted files out of the build. The graded lab on the next page asks you to fix such a Dockerfile on your own.

## Common pitfalls

> [!WARNING]
> - The file must be named `.dockerignore`, with the dot, and sit in the root of the build context, not next to a Dockerfile in a subfolder.
> - Ignoring a file that a `COPY` names directly makes the build fail with `not found`. Do not ignore files the build needs.
> - `.dockerignore` does not change the files on your disk. It only changes what the build receives.
