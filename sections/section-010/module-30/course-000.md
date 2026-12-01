# Use The Build Cache And .dockerignore

A build that takes minutes after every one-line change slows down your work. A build that copies your `.env` file into the image leaks a secret to everyone who can pull it. This module shows how BuildKit reuses earlier work through the build cache, how the order of the instructions decides what it can reuse, and how a `.dockerignore` file keeps unwanted files out of the build.

## What you will learn

After this module, you can:

- read `CACHED` and `DONE` in the BuildKit output and say why a step ran again;
- explain why one changed step makes every later step run again;
- order a Dockerfile so that slow steps stay cached when only the code changes;
- write a `.dockerignore` file that keeps secrets, logs and local folders out of the build context;
- rebuild without the cache with `--no-cache`.

## How the module is laid out

**How The Build Cache Works** builds a small Node.js application twice and changes one file, so you can watch the cache hold and break. **Order Instructions For The Cache** moves the slow step before the copy of the code. **Keep Files Out With .dockerignore** looks at what `COPY . .` copied into the image and removes it from the build context. After that part, a graded lab asks you to fix such a Dockerfile yourself.

## Before you start

You need to write a Dockerfile with `FROM`, `WORKDIR`, `COPY`, `RUN` and `CMD`, build it with `docker build -t name:tag .`, and run a container from it. You do not need to know Node.js; the application is three short files.

## Your playground

The playground is an Ubuntu 24.04 virtual machine with Docker Engine. You are logged in as `student`, who runs `docker` without `sudo`. The image `node:26.14.0-alpine` is already pulled. The folder `~/api` holds a small Node.js application, a Dockerfile that copies everything first, and files that do not belong in an image: `.env`, `logs/` and `node_modules/`. Nothing in the playground is graded.

<!-- astrona:playground -->
