---
title: Common Mistakes
order: 2
summary: What the checks reject and how to fix it.
---

# Common Mistakes

**`sudo docker login`.** The login lands in `/root/.docker/config.json`. The check reads the config of `student`, and pushes as `student` fail with `no basic auth credentials`. Log in without `sudo`.

**`docker login` without a host.** It logs in to Docker Hub. Name the registry: `docker login localhost:5000`.

**Pushing `notes-140-0201:1.0`.** Without the registry host in the name, Docker tries Docker Hub. Tag the image as `localhost:5000/notes-140-0201:1.0` first.

**Removing only one name.** After `docker image rm notes-140-0201:1.0` alone, the image is still on the host under the other name, so the pull downloads nothing new. Remove both names; the output must end with a `Deleted:` line.

**Running `notes-140-0201:1.0`.** After the round trip, that short name points at Docker Hub. Run the full name `localhost:5000/notes-140-0201:1.0`.

**Building again after the pull.** A new build with the old name makes a new image that is not in the registry. Run the pulled image.
