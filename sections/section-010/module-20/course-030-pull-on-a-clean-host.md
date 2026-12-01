# Pull On A Clean Host

A push is only useful if another machine can pull the image and run it. On the build machine you cannot see that, because the image is still in the local image store. This part removes every local copy, so the machine looks like a clean host, pulls the image back from the registry, and checks that it is the same image.

## Remove the local copy

`docker image rm` removes names. When the last name of an image is gone, Docker Engine deletes the image too. Remove both names:

```sh
docker image rm notes:1.0 localhost:5000/notes:1.0
```

```text
Untagged: notes:1.0
Untagged: localhost:5000/notes:1.0
Deleted: sha256:7761615aa216aab3d22a3773de1dbd44edcc1081b213c054eaadf6e04da10128
```

Docker untagged both names and then deleted the image. The nginx base image stays, because `nginx:1.30.8-alpine` still names it. Check that nothing called `notes` is left:

```sh
docker image ls notes
docker image ls localhost:5000/notes
```

```text
IMAGE   ID             DISK USAGE   CONTENT SIZE   EXTRA
IMAGE   ID             DISK USAGE   CONTENT SIZE   EXTRA
```

Both lists are empty. A container cannot start from this image now unless Docker pulls it.

## docker pull

`docker pull` downloads an image by name. Docker Engine contacts the registry in the name, with the login the Docker CLI stored:

```sh
docker pull localhost:5000/notes:1.0
```

```text
1.0: Pulling from notes
0fff4cc78b5a: Pulling fs layer
b90627b8f429: Pulling fs layer
035563a816bc: Already exists
4acdf555d3c1: Download complete
0fff4cc78b5a: Pull complete
Digest: sha256:7761615aa216aab3d22a3773de1dbd44edcc1081b213c054eaadf6e04da10128
Status: Downloaded newer image for localhost:5000/notes:1.0
localhost:5000/notes:1.0
```

The output is shortened; it has one line per layer and state. `Already exists` marks layers that Docker Engine still had from `nginx:1.30.8-alpine`, so it did not download them again. On a host without nginx, every layer would download. The `Digest` line is the same digest that `docker push` printed.

## Check that it is the same image

The digest proves where the image came from. `docker image ls --digests` and the `RepoDigests` field show it:

```sh
docker image ls --digests localhost:5000/notes
docker image inspect --format '{{json .RepoDigests}}' localhost:5000/notes:1.0
```

```text
REPOSITORY             TAG       DIGEST                                                                    IMAGE ID       CREATED         SIZE
localhost:5000/notes   1.0       sha256:7761615aa216aab3d22a3773de1dbd44edcc1081b213c054eaadf6e04da10128   7761615aa216   5 seconds ago   99.4MB
["localhost:5000/notes@sha256:7761615aa216aab3d22a3773de1dbd44edcc1081b213c054eaadf6e04da10128"]
```

`RepoDigests` records the registry, the repository and the digest the image was pulled with. You can pull it the same way on any host with `docker pull localhost:5000/notes@sha256:7761615a...` and the full digest, and you get exactly these bytes, even if someone moves the tag `1.0` later.

## Run the pulled image

Run a container from the pulled name and send a request:

```sh
docker run -d --name notes -p 8080:80 localhost:5000/notes:1.0
curl http://localhost:8080/
```

```text
<!doctype html>
<html>
  <head><title>Team notes</title></head>
  <body>
    <h1>Team notes</h1>
    <p>Served from the image notes.</p>
  </body>
</html>
```

The container ID that `docker run -d` prints is left out. The page comes from the `COPY` layer you built, so the round trip worked. `docker ps` shows the full image name in the `IMAGE` column:

```sh
docker ps --filter name=notes --format '{{.Image}}  {{.Status}}'
```

```text
localhost:5000/notes:1.0  Up 1 second
```

A pull also needs the login when the registry asks for one. After `docker logout localhost:5000`, the same pull fails:

```text
Error response from daemon: failed to resolve reference "localhost:5000/notes:1.0": pull access denied, repository does not exist or may require authorization: authorization failed: no basic auth credentials
```

Clean up with `docker rm -f notes`. You can now move an image from one machine to another through a registry and prove with the digest that it arrived unchanged. The graded lab on the next page asks you to do this round trip on your own.

## Common pitfalls

> [!WARNING]
> - `docker image rm` fails while a container uses the image. Remove the container first, or the image stays.
> - Removing only `notes:1.0` keeps the image under `localhost:5000/notes:1.0`. A later `docker run` then uses the local copy, not the registry.
> - `docker run notes:1.0` after the round trip looks for `docker.io/library/notes:1.0` on Docker Hub. Run the full name `localhost:5000/notes:1.0`.
