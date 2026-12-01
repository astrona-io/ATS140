# The Main Dockerfile Instructions

A Dockerfile with only `FROM` and `COPY` gives an image that holds your file but cannot start it. A useful image also says where the application lives, which settings it reads, which port it listens on and which command starts it. Five more instructions do this: `WORKDIR`, `RUN`, `ENV`, `EXPOSE` and `CMD`. This part adds them one at a time.

## WORKDIR and COPY

`WORKDIR` sets the working directory, the folder that later instructions and the container's command run in. If the folder does not exist, Docker creates it. With `WORKDIR /app`, a relative destination in `COPY` lands in `/app`, so `COPY app.py .` copies the file to `/app/app.py`.

```dockerfile
FROM python:3.14.10-slim
WORKDIR /app
COPY app.py .
```

`COPY <source> <destination>` reads the source from the build context and writes it into the image. The source can be a file, a folder or several files. A destination that ends in `/`, or the `.` of the working directory, is a folder. Use `WORKDIR` instead of `RUN cd /app`: each `RUN` starts a new shell, so a `cd` in one `RUN` is gone in the next.

## RUN

`RUN` runs a command inside the image during the build and saves the changed files as a new layer. You use it to install packages, create folders or generate files. The greeter application needs nothing installed, so here is a short example with the `alpine:3.24.4` image. In a new folder, for example `~/info`, save this as `Dockerfile`:

```dockerfile
FROM alpine:3.24.4
RUN echo "Built with $(cat /etc/alpine-release)" > /build-info.txt
CMD ["cat", "/build-info.txt"]
```

Build it and run it:

```sh
cd ~/info
docker build -t info:1.0 .
docker run --rm info:1.0
```

```text
#4 [1/2] FROM docker.io/library/alpine:3.24.4@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf
#5 [2/2] RUN echo "Built with $(cat /etc/alpine-release)" > /build-info.txt
#5 DONE 0.3s
Built with 3.24.4
```

The output is shortened to the two Dockerfile steps and the line the container prints. The `RUN` line was written in shell form, a plain command line, so Docker ran it with `/bin/sh -c` and the shell filled in `$(cat /etc/alpine-release)` at build time. The file `/build-info.txt` is now part of the image. Remove it with `docker image rm info:1.0` when you are done.

`RUN` runs at build time; it does not start your application. In a lab or playground without internet access, `RUN pip install` or `RUN apk add` fails, because they download packages. The labs in this course ship all application files with the lab, so their `RUN` steps work offline.

## ENV and EXPOSE

`ENV` sets an environment variable in the image. Every later `RUN` sees it, and every container from the image starts with it. The greeter application reads the variable `GREETING`:

```dockerfile
ENV GREETING=Hi
```

When the value has spaces, put it in double quotes: `ENV GREETING="Hello from greeter"`. A container can still replace it at start time with `docker run -e GREETING=Hej`.

`EXPOSE` records which port the application listens on. It is documentation stored in the image; it does not publish the port. You still need `-p host-port:container-port` on `docker run`. The greeter listens on port 8000:

```dockerfile
EXPOSE 8000
```

## CMD

`CMD` sets the default command of a container. It runs when the container starts, not during the build. Write it in exec form, a JSON list of strings:

```dockerfile
CMD ["python", "app.py"]
```

In exec form, Docker starts `python` directly as process 1 of the container. In shell form, `CMD python app.py`, Docker stores `["/bin/sh","-c","python app.py"]`, and process 1 is the shell, not Python. The difference shows in the first process of each container:

```sh
docker exec greeter-exec cat /proc/1/cmdline | tr '\0' ' '
docker exec greeter-shell cat /proc/1/cmdline | tr '\0' ' '
```

```text
python app.py
/bin/sh -c python app.py
```

The two containers ran from images that differ only in the form of `CMD`. When you stop a container, Docker sends the signal `SIGTERM` to process 1. Python gets it in exec form and stops at once. A shell in process 1 does not pass the signal on, so Docker waits 10 seconds and then kills the container. Use the exec form for `CMD`.

## The full Dockerfile

![Diagram: each Dockerfile instruction either adds a file system layer (FROM, COPY, RUN) or only changes the image settings (WORKDIR, ENV, EXPOSE, CMD)](images/instructions-layers-and-settings.svg)

The drawing sorts the instructions into two groups. `FROM`, `COPY` and `RUN` change files and give layers. `WORKDIR`, `ENV`, `EXPOSE` and `CMD` change only the image settings, the image config. Together, the greeter's Dockerfile now reads like this:

```dockerfile
FROM python:3.14.10-slim
WORKDIR /app
COPY app.py .
ENV GREETING=Hi
EXPOSE 8000
CMD ["python", "app.py"]
```

You now know what each of the seven instructions does and why `CMD` belongs in exec form. The open question is how to check that the built image really has these settings, which is the next step.

## Common pitfalls

> [!WARNING]
> - `RUN` runs at build time and `CMD` at start time. `RUN python app.py` hangs the build, because the server never ends.
> - Only the last `CMD` in a Dockerfile counts. A second `CMD` replaces the first.
> - `EXPOSE` does not publish a port. Without `-p`, nothing on the host reaches the container.
> - `RUN cd /app` has no effect on the next instruction. Use `WORKDIR`.
