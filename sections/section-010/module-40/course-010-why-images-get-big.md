# Why Images Get Big

An image holds every file of its base image plus every file that its instructions add. For an application that is built inside the image, that includes the compiler or generator, its packages and the source code, although the running container needs only the output. This part builds such an image and measures it.

## The site

In the playground, the folder `~/site` holds a tiny static site generator:

```sh
cd ~/site
ls -1R
```

```text
.:
Dockerfile
build.js
pages
serve.js

./pages:
01-welcome.txt
02-why.txt
```

`build.js` reads every `.txt` file in `pages/` and writes one HTML page, `dist/index.html`. `serve.js` serves that page on port 8080 with Node.js. The Dockerfile builds and serves in one stage:

```dockerfile
FROM node:26.14.0-alpine
WORKDIR /src
COPY . .
RUN node build.js
EXPOSE 8080
CMD ["node", "serve.js"]
```

## Build and measure it

Build it:

```sh
docker build -t site:1.0 .
```

```text
#7 [3/4] COPY . .
#7 DONE 0.0s

#8 [4/4] RUN node build.js
#8 0.144 built dist/index.html from 2 pages
#8 DONE 0.2s
```

The output is shortened to the last two steps. List the image:

```sh
docker image ls site
```

```text
IMAGE      ID             DISK USAGE   CONTENT SIZE   EXTRA
site:1.0   0f26298e845f        255MB           68MB
```

The page it serves is a few kilobytes, but the image is 255 MB on disk and 68 MB to download. Look at what is inside:

```sh
docker run --rm site:1.0 ls /src
docker run --rm site:1.0 node --version
```

```text
Dockerfile
build.js
dist
pages
serve.js
v26.14.0
```

The image holds the whole Node.js runtime, the generator, the source pages and the Dockerfile. Only `dist/index.html` is needed at run time, and a plain web server could serve it without Node.js.

## Why deleting files does not help

You might try to shrink the image with a final `RUN rm -rf /src/pages /src/build.js`. It does not work. Each instruction adds a read-only layer on top of the ones before it. A later `RUN rm` adds a layer that hides the files, but the earlier layer still holds them, and the image still has to store and send that layer. The same is true for the Node.js runtime from the base image: you cannot remove the layers of `FROM`.

The only way to leave files out of the final image is never to add them to its layers. That needs a second, separate stage, which is the topic of the next part. Remove the test image when you are done:

```sh
docker image rm site:1.0
```

## Common pitfalls

> [!WARNING]
> - `RUN rm` in a later step does not shrink an image. The files stay in the earlier layer.
> - `DISK USAGE` and `CONTENT SIZE` measure different things. Compare the same column for both images.
> - A smaller base image, such as an `alpine` variant, helps, but it still carries the build tools if you build inside it.
