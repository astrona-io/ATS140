---
title: Why Each Step Works
order: 1
summary: How the login, the push and the pull fit together, and how the checks read them.
---

# Why Each Step Works

**The login as `student`.** `docker login` is a Docker CLI command. It stores the login in the config file of the user who runs it, here `/home/student/.docker/config.json`. The check `logged-in` reads that file and decodes the entry for `localhost:5000`.

**The tag before the push.** `docker push` sends an image to the registry named in the image name. `notes-140-0201:1.0` would go to Docker Hub, so the second name `localhost:5000/notes-140-0201:1.0` is needed. The check `pushed` asks the registry API for the tags of `notes-140-0201`.

**Removing both names.** The image is deleted only when its last name is gone. If `notes-140-0201:1.0` stayed, the host would still hold the image, and the pull would prove nothing. The check fails while `notes-140-0201:1.0` exists.

**The pull.** `docker pull` asks the registry for the manifest of the tag, downloads missing layers and records the digest in `RepoDigests`. The check compares that digest with the one the registry reports for the tag, so the running image must be the one in the registry.

**The run with `-p 8082:80`.** nginx listens on port 80 in the container. The check reads the page on host port 8082 and the image name of the container.
