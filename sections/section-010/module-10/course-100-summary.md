# Summary

A Dockerfile is a text file with one instruction per line. `docker build -t name:tag .` sends it, together with the build context (the folder given at the end of the command), to Docker Engine. BuildKit in Docker Engine runs the instructions from top to bottom and stores the result as a named image. Its output shows one numbered step per instruction that changes files.

`FROM` picks the base image and always comes first. `WORKDIR` sets the folder that later instructions and the container command use, and creates it when needed. `COPY` copies files from the build context into the image, and `RUN` runs a command at build time; both add a layer. `ENV` sets an environment variable, `EXPOSE` documents a port, and `CMD` sets the default command; these change only the image config. Write `CMD` in exec form, `CMD ["python", "app.py"]`, so the application is process 1 and receives the stop signal.

`docker image history` lists the instructions behind an image and the size of each layer. `docker image inspect --format` prints single fields of the config, such as `.Config.Cmd` or `.Config.Env`. A container from the image starts with these settings, and `docker run` can still replace them with `-e` or a command after the image name.

Key facts to remember:

- `RUN` runs during the build; `CMD` runs when a container starts.
- `EXPOSE` does not publish a port; `-p` on `docker run` does.
- `COPY` reads only from the build context.
- Without a tag, Docker uses `latest`.

<!-- astrona:playground:destroy -->
