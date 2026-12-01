# Image Names, Tags And Digests

When you type `docker pull nginx:1.30.8-alpine`, Docker has to find the image on some server. The name itself tells Docker where to look. Before you push an image of your own, you need to read such a name part by part, because the name decides which registry the image goes to.

## The parts of an image name

A full image name has up to four parts:

```text
localhost:5000/notes:1.0@sha256:7761615aa216aab3d22a3773de1dbd44edcc1081b213c054eaadf6e04da10128
└─registry───┘ └repo┘ └tag┘ └─digest────────────────────────────────────────────────────────────┘
```

The registry is the host name, with an optional port, of the server that stores the image. The repository is the name of one image inside the registry; it can have path parts, such as `team/notes`. The tag is a label for one version of the repository. The digest is the SHA-256 hash of the image's manifest, the small JSON document that lists its layers and config.

Docker fills in what you leave out. `notes:1.0` has no registry part, so Docker uses Docker Hub, `docker.io`, and the official-image namespace `library`. That is why the build output says `naming to docker.io/library/notes:1.0`. Without a tag, Docker uses `latest`.

A tag can move: the next build with the same name and tag points it at a new image. A digest never moves, because it is computed from the content. Use a tag to say which version you want, and a digest when you need exactly the same bytes every time.

## Build the image

In the playground, the folder `~/notes` holds a page and a two-line Dockerfile:

```dockerfile
FROM nginx:1.30.8-alpine
COPY index.html /usr/share/nginx/html/index.html
```

Build it:

```sh
cd ~/notes
docker build -t notes:1.0 .
```

```text
#6 [2/2] COPY index.html /usr/share/nginx/html/index.html
#6 DONE 0.1s

#7 exporting to image
#7 exporting layers 0.0s done
#7 exporting manifest sha256:fcc3a6bf7505c265e8ec1d1df7e789d3357851ce6f1a5dc5ab8e3bde44b61b0d done
#7 exporting config sha256:c771257fb10f333ce249ac0b5e46c72a71f32af9b065e8fe35284ddc91f20639 done
#7 exporting attestation manifest sha256:ecd94ac1fd7cc185fceb6fc898bace345f51f7fc32f80ef07d11fedfd89ce582 done
#7 exporting manifest list sha256:7761615aa216aab3d22a3773de1dbd44edcc1081b213c054eaadf6e04da10128 done
#7 naming to docker.io/library/notes:1.0 done
#7 unpacking to docker.io/library/notes:1.0 0.0s done
#7 DONE 0.1s
```

The output shows only the end of the build. The last lines show what the build stored. The manifest lists the layers and the config. The attestation manifest holds build information that BuildKit adds. The manifest list, also called an image index, points at both. Its digest, `sha256:7761615aa216...`, is the image ID that Docker shows.

## Add a registry name with docker tag

`docker push` sends an image to the registry named in the image name. `notes:1.0` names Docker Hub, so you first give the image a second name that starts with the lab registry, `localhost:5000`. `docker tag` adds a name; it does not copy anything:

```sh
docker tag notes:1.0 localhost:5000/notes:1.0
docker image ls notes
docker image ls localhost:5000/notes
```

```text
IMAGE       ID             DISK USAGE   CONTENT SIZE   EXTRA
notes:1.0   7761615aa216       99.4MB         28.8MB
IMAGE                      ID             DISK USAGE   CONTENT SIZE   EXTRA
localhost:5000/notes:1.0   7761615aa216       99.4MB         28.8MB
```

Both names show the same ID, `7761615aa216`. They are two names for one image, and the disk holds it once. Removing one name later leaves the other in place.

![Diagram: docker tag gives notes:1.0 a second name for the registry, docker push uploads it after docker login, and docker pull brings it back to a clean host](images/push-pull-flow.svg)

The drawing shows the whole round trip of this module. You now have an image whose name points at the lab registry. What is still open is how to get it there, because this registry does not accept uploads from anyone.

## Common pitfalls

> [!WARNING]
> - `docker push notes:1.0` tries Docker Hub, not your registry. The registry host must be the first part of the name.
> - `docker tag` does not rename. The old name stays until you remove it with `docker image rm`.
> - A tag is not a version promise. `latest` is only the default tag name, not "the newest image".
