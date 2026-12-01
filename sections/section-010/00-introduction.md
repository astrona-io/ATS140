# Building Images

Ready-made images from Docker Hub take you a long way, but sooner or later you need an image of your own application. An image is a read-only set of file system layers plus settings, such as the command a container starts with. You do not create those layers by hand. You write a Dockerfile, a text file with one instruction per line, and Docker builds the image from it.

Building is only half of the work. An image on your laptop helps nobody else, so you also push it to a registry, a server that stores images, and pull it on the machine that runs it. A good build is also fast and small: Docker reuses work from earlier builds, leaves out files the image does not need, and can keep build tools out of the final image.

In this section, you write your first Dockerfile, build an image and run it. You then name images for a registry, log in, push and pull. Finally, you make builds faster with the build cache and a `.dockerignore` file, and make images smaller with multi-stage builds.

## What you will learn

The section moves from a first Dockerfile to images that are ready to share:

- **Write A Dockerfile.** The instructions `FROM`, `WORKDIR`, `COPY`, `RUN`, `ENV`, `EXPOSE` and `CMD`, and how `docker build` turns them into an image you can run.
- **Tag, Push And Pull Images.** Image names, tags and digests, `docker tag`, `docker login`, `docker push` and `docker pull` against a registry that asks for a login.
- **Use The Build Cache And .dockerignore.** How BuildKit decides which steps to run again, how the order of instructions changes build time, and how `.dockerignore` keeps files out of the build.
- **Make Images Smaller With Multi-Stage Builds.** Why images grow, and how a second `FROM` with `COPY --from` keeps only the result of a build.

## How this section works

Every module is hands-on. Its playground is a private Ubuntu 24.04 virtual machine with Docker Engine and the base images the module needs already pulled, so every build works without the internet. You read a part, try the commands in the playground, and then move on.

Each module also has a graded lab right after the part it practises. In the lab you build, push or run an image on a fresh machine, and the platform checks the image, the registry and the running container.

## By the end of this section

You will be able to:

- write a Dockerfile for a small application and build it with `docker build -t`;
- read the build output and the image settings with `docker image history` and `docker image inspect`;
- tag an image for a registry, log in, push it, and pull it back on a machine that does not have it;
- order Dockerfile instructions so the build cache skips slow steps, and keep files out of the build context with `.dockerignore`;
- split a build into stages and copy only the result into a small final image.
