---
title: "Guided Practice: Write A Dockerfile"
---
# Guided Practice: Write A Dockerfile

Work in the playground terminal. It is a shell inside an Ubuntu 24.04 virtual machine, logged in as `student`, who runs `docker` without `sudo`. Nothing here is graded, and you can break and retry as often as you like.

## Starting state

Docker Engine runs, the base images are pulled, and the folder `~/greeter` holds the application. Check it:

```sh
docker image ls
ls ~/greeter
```

The images `python:3.14.10-slim` and `alpine:3.24.4` are listed, and the folder holds only `app.py`. Builds here use only these two base images, so they work without the internet.

## Suggested exercises

1. In `~/greeter`, write the two-line Dockerfile with `FROM` and `COPY`, build it as `greeter:0.1`, and list `/app` with `docker run --rm greeter:0.1 ls -l /app`.
2. Add `WORKDIR`, `ENV GREETING=Hi`, `EXPOSE 8000` and `CMD ["python", "app.py"]`, build `greeter:1.0`, and run it with `-p 8080:8000`. Send a request with `curl http://localhost:8080/`.
3. Read the image with `docker image history greeter:1.0` and `docker image inspect --format '{{json .Config}}' greeter:1.0`. Find each instruction of your Dockerfile.
4. Change `CMD` to shell form, build `greeter:shell`, and compare `/proc/1/cmdline` in both containers. Time `docker stop` for each one.
5. In a new folder, write a Dockerfile for `alpine:3.24.4` with a `RUN` line that writes a file, and a `CMD` that prints it.
6. Remove your containers with `docker rm -f` and your images with `docker image rm`.
