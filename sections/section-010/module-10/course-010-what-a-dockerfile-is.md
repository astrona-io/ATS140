# What A Dockerfile Is

You have a small Python web application, and you want to run it in a container on any machine with Docker. For that you need an image that holds Python, the application file and the command that starts it. You could start a container, copy files into it by hand and save the result, but nobody could repeat those steps exactly. A Dockerfile solves this: it writes the steps down, so every build makes the same image.

## A first Dockerfile

A Dockerfile is a text file named `Dockerfile` with one instruction per line. Each instruction is a keyword in capital letters followed by its arguments. Docker reads the file from top to bottom and builds the image step by step.

In the playground, the folder `~/greeter` holds the application:

```sh
cd ~/greeter
ls
```

```text
app.py
```

`app.py` is a small web server from the Python standard library. It answers every request with a greeting. In the folder `~/greeter`, save this as `Dockerfile`:

```dockerfile
FROM python:3.14.10-slim
COPY app.py /app/app.py
```

`FROM` names the base image, the image your image starts from. Here it is the official Python image in the `slim` variant, which already has Python 3.14 installed. `COPY` copies `app.py` from your folder into the image, to the path `/app/app.py`. Every Dockerfile starts with `FROM`, because every image needs a starting file system.

## The build

The `docker build` command sends a folder to Docker Engine and asks it to build an image from the Dockerfile in that folder. That folder is the build context: the set of files that `COPY` can read. The `.` at the end of the command means "the current folder". The option `-t` gives the new image a name and a tag.

Build it:

```sh
docker build -t greeter:0.1 .
```

```text
#0 building with "default" instance using docker driver

#1 [internal] load build definition from Dockerfile
#1 transferring dockerfile: 158B done
#1 DONE 0.0s

#2 [internal] load metadata for docker.io/library/python:3.14.10-slim
#2 DONE 0.1s

#3 [internal] load .dockerignore
#3 transferring context: 2B done
#3 DONE 0.0s

#4 [internal] load build context
#4 transferring context: 680B done
#4 DONE 0.0s

#5 [1/2] FROM docker.io/library/python:3.14.10-slim@sha256:f57c4c23b985d95deea5bc5249e2f9c8a512b4cc9d5d3fd31900cbd2f5f0a604
#5 resolve docker.io/library/python:3.14.10-slim@sha256:f57c4c23b985d95deea5bc5249e2f9c8a512b4cc9d5d3fd31900cbd2f5f0a604 0.0s done
#5 DONE 0.0s

#6 [2/2] COPY app.py /app/app.py
#6 DONE 0.1s

#7 exporting to image
#7 exporting layers 0.0s done
#7 exporting manifest sha256:14c366ee858e9d63fe7110a8479661d61623bf8052c551991ba44f82ddd3aa81 0.1s done
#7 exporting config sha256:c5be8eb520d6b09fded5e4f3fd021c076cad17686f68f8ee289fcdec7f236145 done
#7 exporting attestation manifest sha256:a556e9438cf7ed8cdff1b1bee1145c8fd1092634392ffe78ce895fa20d4a8e5b done
#7 exporting manifest list sha256:7a008dcd1c6c84e4217b1c4b16951e561c643554a1ac978a872acdbbb360d811 done
#7 naming to docker.io/library/greeter:0.1 done
#7 unpacking to docker.io/library/greeter:0.1 0.0s done
#7 DONE 0.2s
```

The output comes from BuildKit, the build engine inside Docker Engine; a few repeated progress lines are left out here. Each `#N` is one step. The `[internal]` steps read the Dockerfile, look up the base image and receive the build context (`680B`, the size of `app.py`). The steps `[1/2]` and `[2/2]` are the two instructions of your Dockerfile. The last step, `exporting to image`, stores the result and gives it the name `greeter:0.1`.

![Diagram: docker build sends the Dockerfile and the build context to Docker Engine, which turns each instruction into a layer or a setting of the image](images/dockerfile-to-image.svg)

The drawing shows who does the work. The Docker CLI only sends the request and the build context. Docker Engine, through BuildKit, runs each instruction: `FROM` gives the base layers, `COPY` adds a new layer on top, and the finished image is stored next to the images you pulled.

## Check the new image

The new image is listed like any pulled image:

```sh
docker image ls greeter
```

```text
IMAGE         ID             DISK USAGE   CONTENT SIZE   EXTRA
greeter:0.1   7a008dcd1c6c        201MB         43.8MB
```

`DISK USAGE` is the size of the unpacked layers on disk, and `CONTENT SIZE` is the size of the compressed layers, as a registry would store them. Almost all of it comes from the Python base image; `app.py` adds only a few hundred bytes.

To see that the file is really inside the image, start a short-lived container that lists the folder. `--rm` removes the container when the command ends:

```sh
docker run --rm greeter:0.1 ls -l /app
```

```text
total 4
-rw-r--r--. 1 root root 573 Dec  1 11:48 app.py
```

The image works, but it does not know how to start the application yet: `docker run greeter:0.1` with no command would start the base image's default command, the Python prompt. The next part adds the instructions that set the folder, the settings and the start command. Remove the test image before you go on:

```sh
docker image rm greeter:0.1
```

```text
Untagged: greeter:0.1
Deleted: sha256:7a008dcd1c6c84e4217b1c4b16951e561c643554a1ac978a872acdbbb360d811
```

You now know what a Dockerfile, a base image and a build context are, and how `docker build -t` makes a named image. What is still open is how to make that image start the application by itself.

## Common pitfalls

> [!WARNING]
> - The file must be called `Dockerfile` with a capital `D` and no extension. `dockerfile.txt` is not found, and the build stops with `failed to read dockerfile`.
> - Do not forget the `.` at the end of `docker build`. It is the build context, and `COPY` can only read files inside it.
> - `COPY` paths on the left are relative to the build context, not to the Dockerfile's own location or your home folder. A file outside the context fails with `"/missing.py": not found`.
