# Write A Dockerfile

Every image you have run so far was built by someone else. This module shows how to build your own. You write a Dockerfile for a small Python web application, build an image from it with `docker build`, and run a container from that image.

## What you will learn

After this module, you can:

- explain what a Dockerfile and a build context are;
- use the instructions `FROM`, `WORKDIR`, `COPY`, `RUN`, `ENV`, `EXPOSE` and `CMD`;
- choose the exec form of `CMD` and say why it matters;
- build an image with `docker build -t name:tag .` and read the BuildKit output;
- check the result with `docker image ls`, `docker image history` and `docker image inspect`, and run it with a published port.

## How the module is laid out

**What A Dockerfile Is** starts with a two-line Dockerfile and the build that turns it into an image. **The Main Dockerfile Instructions** adds one instruction at a time until the application is complete. **Build, Inspect And Run Your Image** builds the full image, looks inside it and runs it. After that part, a graded lab asks you to write and build a Dockerfile on your own.

## Before you start

You need a shell and the basics of `docker run`: start a container with `-d` and `--name`, publish a port with `-p`, and remove the container with `docker rm -f`. An image is a read-only set of file system layers plus settings; a container is a process that runs from an image.

## Your playground

The playground is an Ubuntu 24.04 virtual machine with Docker Engine. You are logged in as the user `student`, who runs `docker` without `sudo`. The base images `python:3.14.10-slim` and `alpine:3.24.4` are already pulled, and the folder `~/greeter` holds a small Python web application, `app.py`. Nothing in the playground is graded.

<!-- astrona:playground -->
