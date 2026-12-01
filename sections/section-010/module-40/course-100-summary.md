# Summary

An image holds every layer of its base image plus every layer its instructions add. When an application is built inside the image, the build tools, their packages and the source stay in it, although the running container needs only the result. A later `RUN rm` does not help: it adds a layer that hides the files, while the earlier layer still stores them.

A multi-stage build uses several `FROM` instructions in one Dockerfile. Each starts a stage with its own base image. `FROM node:26.14.0-alpine AS build` names a stage, and `COPY --from=build` copies single files out of it into a later stage. Only the last stage becomes the tagged image, so a final stage on `nginx:1.30.8-alpine` holds nginx and the generated site, and no Node.js.

`docker image ls` and `docker image inspect --format '{{.Size}}'` compare the sizes; in this module the multi-stage image was well under half the size of the single-stage one. `docker run --rm <image> sh -c 'command -v node'` and `docker image history` show what the final image holds. `docker build --target <stage>` builds and tags one stage alone.

Key facts to remember:

- Only the last stage becomes the image unless `--target` picks another.
- `COPY --from` copies from a stage, not from the build context.
- Copy only the result folder into the final stage.
- Deleting files in a later layer does not make an image smaller.

<!-- astrona:playground:destroy -->
