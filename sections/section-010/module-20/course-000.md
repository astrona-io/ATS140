# Tag, Push And Pull Images

An image you build lives only in the image store of the Docker Engine that built it. To run it on a server, or to share it with a team, you push it to a registry and pull it on the other machine. This module names an image for a registry, logs in to a registry that asks for a password, pushes the image, and pulls it back on a host that does not have it.

## What you will learn

After this module, you can:

- read the parts of an image name: registry, repository, tag and digest;
- give an image a second name with `docker tag`;
- log in to a registry with `docker login` and say where Docker keeps the login;
- push an image with `docker push` and list what the registry holds;
- remove the local copy, pull the image back with `docker pull`, and run it.

## How the module is laid out

**Image Names, Tags And Digests** explains what each part of a name means and adds a registry name with `docker tag`. **Log In And Push To A Registry** shows the error you get without a login, then logs in and pushes. **Pull On A Clean Host** removes the local copy, pulls the image back by its name, and checks that the result is the same image. After that part, a graded lab asks you to do the whole round trip yourself.

## Before you start

You need to build an image from a Dockerfile with `docker build -t name:tag .` and run a container with `-d`, `--name` and `-p`. A registry is a server that stores images and hands them out by name, such as Docker Hub.

## Your playground

The playground is an Ubuntu 24.04 virtual machine with Docker Engine. You are logged in as `student`, who runs `docker` without `sudo`. A lab registry runs on `localhost:5000` and asks for a login: the user is `learner` and the password is `practice-140`. The folder `~/notes` holds a Dockerfile and an `index.html` page for the `nginx:1.30.8-alpine` image, which is already pulled. Nothing in the playground is graded.

<!-- astrona:playground -->
