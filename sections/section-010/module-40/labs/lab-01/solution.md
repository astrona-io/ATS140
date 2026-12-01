# Shrink An Image With A Multi-Stage Build — Solution

You solve this lab with a seven-line Dockerfile, one build and one run. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

```sh
cd ~/site-140-0401
ls -1R
cat Dockerfile
docker image ls site-140-0401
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
FROM node:26.14.0-alpine
WORKDIR /src
COPY . .
RUN node build.js
EXPOSE 8080
CMD ["node", "serve.js"]
IMAGE               ID             DISK USAGE   CONTENT SIZE   EXTRA
site-140-0401:1.0   c9a5343525eb        255MB           68MB
```

The single-stage image carries Node.js only to serve one HTML file.

## Step 2: write the multi-stage Dockerfile (check `multi-stage-image`)

Replace the content of `Dockerfile` with this:

```dockerfile
FROM node:26.14.0-alpine AS build
WORKDIR /src
COPY . .
RUN node build.js

FROM nginx:1.30.8-alpine
COPY --from=build /src/dist/ /usr/share/nginx/html/
```

The first stage generates the site. The final stage starts from nginx and copies only `dist/`. nginx brings its own `CMD`, which serves `/usr/share/nginx/html` on port 80.

## Step 3: build and compare (check `multi-stage-image`)

```sh
docker build -t site-140-0401:2.0 .
docker image ls site-140-0401
docker image inspect --format '{{.Size}}' site-140-0401:1.0 site-140-0401:2.0
```

```text
IMAGE               ID             DISK USAGE   CONTENT SIZE   EXTRA
site-140-0401:1.0   c9a5343525eb        255MB           68MB
site-140-0401:2.0   8867679cbf63       99.5MB         28.8MB
255130243
99447981
```

The build output is left out; your IDs are different. `99447981` is less than half of `255130243`. Check that Node.js is gone:

```sh
docker run --rm site-140-0401:2.0 sh -c 'command -v node || echo no node here'
```

```text
no node here
```

## Step 4: run the image (check `site-served`)

```sh
docker run -d --name site-140-0401 -p 8084:80 site-140-0401:2.0
docker ps --filter name=site-140-0401 --format '{{.Image}}  {{.Status}}'
curl http://localhost:8084/
```

```text
site-140-0401:2.0  Up 1 second
<!doctype html><html><head><title>site-140-0401</title></head><body><h1>site-140-0401</h1><section><h2>Welcome</h2><p>This site is built in one stage and served in another.</p></section><section><h2>Why multi-stage</h2><p>The build tools stay in the build stage. The final image holds only the result.</p></section><footer>Built by build.js with Node.js v26.14.0</footer></body></html>
```

The container ID that `docker run -d` prints is left out.

## Step 5: submit

Watch `astrona submit --watch` until every check is green, then stop it with Ctrl+C and grade for real:

```sh
astrona submit
```

`astrona submit` records the result and ends the attempt.
