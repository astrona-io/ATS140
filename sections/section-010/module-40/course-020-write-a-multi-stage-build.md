# Write A Multi-Stage Build

A multi-stage build uses more than one `FROM` in one Dockerfile. Each `FROM` starts a new stage with its own base image and its own layers. Only the last stage becomes the image you tag; the earlier stages exist only during the build. With `COPY --from`, a later stage takes single files out of an earlier one. This part splits the site into a build stage with Node.js and a serve stage with nginx.

## Two stages

![Diagram: the build stage on node:26.14.0-alpine generates dist/index.html, COPY --from=build copies only that folder into the final stage on nginx:1.30.8-alpine](images/multi-stage-build.svg)

The drawing shows the plan. The first stage has Node.js and the source and runs `build.js`. The second stage starts from `nginx:1.30.8-alpine`, a small web server, and receives only the generated `dist/` folder. In `~/site`, replace the content of `Dockerfile` with this:

```dockerfile
FROM node:26.14.0-alpine AS build
WORKDIR /src
COPY . .
RUN node build.js

FROM nginx:1.30.8-alpine
COPY --from=build /src/dist/ /usr/share/nginx/html/
```

`AS build` gives the first stage a name. `COPY --from=build` copies from that stage instead of from the build context. `/usr/share/nginx/html/` is the folder that the nginx image serves, and nginx already has a `CMD` that starts the server on port 80, so the final stage needs no `CMD` or `EXPOSE` of its own.

## Build it

Build it as `site:2.0`:

```sh
docker build -t site:2.0 .
```

```text
#8 [build 2/4] WORKDIR /src
#8 CACHED

#9 [build 3/4] COPY . .
#9 DONE 0.0s

#10 [build 4/4] RUN node build.js
#10 0.085 built dist/index.html from 2 pages
#10 DONE 0.1s

#6 [stage-1 1/2] FROM docker.io/library/nginx:1.30.8-alpine@sha256:8eb04fe3b385090e9aa02961f77398ad09b6bf33ab07f6669a5bb7acce22c0d3
#6 CACHED

#11 [stage-1 2/2] COPY --from=build /src/dist/ /usr/share/nginx/html/
#11 DONE 0.0s
```

The output is shortened to the Dockerfile steps. Each step now carries its stage name: `build` for the named stage, and `stage-1` for the unnamed last stage. BuildKit runs stages in parallel where it can, so the order of the lines can vary.

## Compare the sizes

Build the single-stage version from the last part again as `site:1.0`, or keep it if you still have it, and compare:

```sh
docker image ls site
docker image inspect --format '{{.Size}}' site:1.0 site:2.0
```

```text
IMAGE      ID             DISK USAGE   CONTENT SIZE   EXTRA
site:1.0   0f26298e845f        255MB           68MB
site:2.0   aaa8bdf4125f       99.5MB         28.8MB
255134445
99447991
```

The multi-stage image is less than half the size: 28.8 MB instead of 68 MB to download. `.Size` gives the exact number of bytes. Most of the remaining size is nginx and Alpine Linux; the site itself is 4.1 kB.

## Check what the final image holds

```sh
docker run --rm site:2.0 ls /usr/share/nginx/html
docker run --rm site:2.0 sh -c 'command -v node || echo no node here'
docker image history site:2.0 | head -2
```

```text
50x.html
index.html
no node here
IMAGE          CREATED        CREATED BY                                      SIZE      COMMENT
aaa8bdf4125f   1 second ago   COPY /src/dist/ /usr/share/nginx/html/ # bui…   4.1kB     buildkit.dockerfile.v0
```

Node.js, `build.js` and the pages are not in the image. The history shows only the nginx layers and one 4.1 kB layer from `COPY --from`. Run it and request the page:

```sh
docker run -d --name site -p 8080:80 site:2.0
curl http://localhost:8080/
```

```text
<!doctype html><html><head><title>site</title></head><body><h1>site</h1><section><h2>Welcome</h2><p>This site is built in one stage and served in another.</p></section><section><h2>Why multi-stage</h2><p>The build tools stay in the build stage. The final image holds only the result.</p></section><footer>Built by build.js with Node.js v26.14.0</footer></body></html>
```

The container ID is left out. The footer still names Node.js, because Node.js wrote the page in the build stage.

## Build one stage with --target

`--target` stops the build at a named stage and tags that stage. That helps when you need to look inside the build stage:

```sh
docker build --target build -t site:build .
docker image ls site
```

```text
IMAGE        ID             DISK USAGE   CONTENT SIZE   EXTRA
site:1.0     0f26298e845f        255MB           68MB
site:2.0     aaa8bdf4125f       99.5MB         28.8MB
site:build   4188b0677a91        255MB           68MB
```

The build output is left out. `site:build` is as big as the single-stage image, because it is the Node.js stage. Clean up with `docker rm -f site` and `docker image rm site:1.0 site:2.0 site:build`.

You can now write a multi-stage build, prove that it is smaller and check what it holds. The graded lab on the next page asks you to do this for a new site on your own.

## Common pitfalls

> [!WARNING]
> - `COPY --from=build` needs the exact stage name from `AS build`. A wrong name makes Docker look for an image with that name.
> - The last stage is the image. A stage you add after the serve stage becomes the result instead.
> - Copy the folder with the result, not the whole `/src`, or the source comes back into the final image.
