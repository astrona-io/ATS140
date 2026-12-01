---
title: Starting Environment
---
# Starting Environment

The lab is one Ubuntu 24.04 virtual machine. You are logged in as `student`, who runs `docker` without `sudo`. Docker Engine 29.10.1 runs, and the image `nginx:1.30.8-alpine` is already pulled. The container `registry` runs the image `registry:3.1.2` on `localhost:5000` with htpasswd authentication; the user is `builder` and the password is `push-140-0201`. The folder `/home/student/notes-140-0201/` holds a two-line Dockerfile and `index.html`. No image `notes-140-0201` exists yet, and `student` is not logged in to any registry.
