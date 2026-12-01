# Make Images Smaller With Multi-Stage Builds

Many applications need big tools to build but only a few files to run. A static website needs Node.js to generate its pages, but a web server alone can serve them. When the tools stay in the image, every pull downloads them and every scan reports their bugs. This module shows where the size of an image comes from and how a multi-stage build leaves the build tools behind.

## What you will learn

After this module, you can:

- explain why a single-stage image carries its build tools and why `RUN rm` does not shrink it;
- write a multi-stage Dockerfile with named stages and `COPY --from`;
- compare image sizes with `docker image ls` and `docker image inspect`;
- check that the final image holds no build tools;
- build one stage alone with `--target`.

## How the module is laid out

**Why Images Get Big** builds a small static site in one stage and looks at what the image holds. **Write A Multi-Stage Build** splits the same Dockerfile into a build stage and a serve stage and compares the results. After that part, a graded lab asks you to do this on your own.

## Before you start

You need to write and build a Dockerfile with `FROM`, `WORKDIR`, `COPY`, `RUN` and `CMD`, and run a container with a published port. You do not need to know Node.js or nginx.

## Your playground

The playground is an Ubuntu 24.04 virtual machine with Docker Engine. You are logged in as `student`, who runs `docker` without `sudo`. The images `node:26.14.0-alpine`, `nginx:1.30.8-alpine` and `busybox:1.37.0` are already pulled. The folder `~/site` holds a tiny static site generator, `build.js`, a small server, `serve.js`, and two pages in `pages/`. Nothing in the playground is graded.

<!-- astrona:playground -->
