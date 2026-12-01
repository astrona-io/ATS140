# Build, Inspect And Run Your Image

A Dockerfile is only a plan until you build it, and a build that succeeds does not prove that the image is right. A missing `ENV` or a wrong `CMD` shows up only when a container fails to start. This part builds the full greeter image, reads its layers and settings, and runs it with a published port.

## Build with a name and a tag

In `~/greeter`, replace the content of `Dockerfile` with the full version:

```dockerfile
FROM python:3.14.10-slim
WORKDIR /app
COPY app.py .
ENV GREETING=Hi
EXPOSE 8000
CMD ["python", "app.py"]
```

Build it with the name `greeter` and the tag `1.0`:

```sh
docker build -t greeter:1.0 .
```

```text
#4 [1/3] FROM docker.io/library/python:3.14.10-slim@sha256:f57c4c23b985d95deea5bc5249e2f9c8a512b4cc9d5d3fd31900cbd2f5f0a604
#4 resolve docker.io/library/python:3.14.10-slim@sha256:f57c4c23b985d95deea5bc5249e2f9c8a512b4cc9d5d3fd31900cbd2f5f0a604 done
#4 DONE 0.0s

#5 [internal] load build context
#5 transferring context: 680B done
#5 DONE 0.0s

#6 [2/3] WORKDIR /app
#6 CACHED

#7 [3/3] COPY app.py .
#7 DONE 0.3s

#8 exporting to image
#8 exporting layers 0.1s done
#8 exporting manifest sha256:941f48647ace6d6f3abb8a089fee178d734817acffc8a3139931af6d51987c47 done
#8 exporting config sha256:819175858c6fb467197e16192aaa96057ac730c6ebbfafed2fdfebfc2d28f59e done
#8 exporting attestation manifest sha256:1357ab7ba3ed1676baaafd033d3d641d86644e0b7971f386cd619ae395c5c787 done
#8 exporting manifest list sha256:20a854d40a4d75cf512566b845369f4a9b18d6c8433b190edac4c64038b7c4c4 done
#8 naming to docker.io/library/greeter:1.0 done
#8 unpacking to docker.io/library/greeter:1.0 done
#8 DONE 0.1s
```

The output starts at the `FROM` step; the `[internal]` steps before it are the same as in any build. BuildKit counts three steps, `[1/3]` to `[3/3]`, because only `FROM`, `WORKDIR` and `COPY` do work on files. `ENV`, `EXPOSE` and `CMD` change only settings, so they get no step of their own. `WORKDIR` says `CACHED` because an earlier build on this machine already ran the same step; on a fresh machine it says `DONE`.

The name before the colon is the repository, and the part after it is the tag, a label for one version. If you leave the tag out, Docker uses `latest`. A version tag such as `1.0` says exactly which build you mean.

## Look at the layers and the settings

`docker image history` lists the instructions that made an image, newest first:

```sh
docker image history greeter:1.0
```

```text
IMAGE          CREATED         CREATED BY                                      SIZE      COMMENT
20a854d40a4d   2 seconds ago   CMD ["python" "app.py"]                         0B        buildkit.dockerfile.v0
<missing>      2 seconds ago   EXPOSE 8000/tcp                                 0B        buildkit.dockerfile.v0
<missing>      2 seconds ago   ENV GREETING=Hi                                 0B        buildkit.dockerfile.v0
<missing>      2 seconds ago   COPY app.py . # buildkit                        4.1kB     buildkit.dockerfile.v0
<missing>      2 minutes ago   WORKDIR /app                                    0B        buildkit.dockerfile.v0
<missing>      7 days ago      CMD ["python3"]                                 0B        buildkit.dockerfile.v0
```

The output is cut after the first lines of the base image. Your five instructions are at the top. Only `COPY` has a size: it is the one layer you added. The rows from 7 days ago belong to `python:3.14.10-slim`, and its own `CMD ["python3"]` is the default that your `CMD` replaces. `<missing>` only means that those steps have no image ID of their own.

`docker image inspect` prints the full image config as JSON. With `--format` and a Go template, you print just the fields you need:

```sh
docker image inspect --format '{{json .Config.Cmd}} {{.Config.WorkingDir}} {{json .Config.ExposedPorts}}' greeter:1.0
docker image inspect --format '{{json .Config.Env}}' greeter:1.0
```

```text
["python","app.py"] /app {"8000/tcp":{}}
["PATH=/usr/local/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin","LANG=C.UTF-8","PYTHON_VERSION=3.14.10","PYTHON_SHA256=de414a57119abef52784d8993e341d53aed635fc2b05c2607d9f98a2c5b72032","GREETING=Hi"]
```

The command, the working directory, the exposed port and your `GREETING` are all in the image. The other variables come from the base image.

## Run the image

Start a container from the image, publish container port 8000 on host port 8080, and send a request:

```sh
docker run -d --name greeter -p 8080:8000 greeter:1.0
curl http://localhost:8080/
```

```text
918ad322e7e9ceab17e3761afc9cd7b9702559099d0921f746be49519ec0a6a3
Hi from greeter
```

Docker Engine started `python app.py` in `/app`, as `CMD` and `WORKDIR` said, and the application read `GREETING=Hi`. The container log shows the server start and your request:

```sh
docker logs greeter
```

```text
greeter listening on port 8000
172.17.0.1 - - [01/Dec/2026 11:48:35] "GET / HTTP/1.1" 200 -
```

A value from `ENV` is only a default. `-e` on `docker run` replaces it for one container:

```sh
docker run --rm -e GREETING=Hej greeter:1.0 python -c 'import os; print(os.environ["GREETING"])'
```

```text
Hej
```

This command also replaced `CMD`: everything after the image name is the command for this one container. Clean up the container and the image when you are done:

```sh
docker rm -f greeter
docker image rm greeter:1.0
```

You can now build an image with a name and tag, check its layers and settings, and run it. The graded lab on the next page asks you to do this for a new application without help.

## Common pitfalls

> [!WARNING]
> - A container that exits at once usually has a wrong `CMD`. Read `docker logs <name>` before you change anything.
> - `docker build` without `-t` gives an image with no name. It shows as `<none>` and is hard to find again.
> - The same name and tag on a new build moves the tag to the new image. The old image stays on disk without a name until you remove it.
