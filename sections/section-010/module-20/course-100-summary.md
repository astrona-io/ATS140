# Summary

An image name has up to four parts: the registry host, the repository, the tag and the digest. Docker fills in `docker.io/library` and `latest` when they are missing, so a name without a registry part always means Docker Hub. A tag is a label that can move to a new image; a digest is the SHA-256 hash of the image's manifest and always means the same content.

`docker tag` adds a second name, such as `localhost:5000/notes:1.0`, to an image without copying it. `docker push` sends the image to the registry in its name. A registry with authentication refuses the push with `no basic auth credentials` until you run `docker login` with the registry host. The Docker CLI stores the login in the user's own `~/.docker/config.json`, encoded but not encrypted, so production machines use a credential helper and scripts use `--password-stdin`.

`docker image rm` removes names and deletes the image when the last name is gone. `docker pull` brings it back from the registry, downloads only missing layers, and prints the digest. `docker image ls --digests` and `RepoDigests` show that digest, so you can prove that the pulled image is the one you pushed.

Key facts to remember:

- The registry host must be the first part of the name you push.
- `docker push` and `docker pull` print the same digest for the same image.
- A login belongs to one user; `sudo docker` does not see it.
- `docker logout <host>` removes a stored login.

<!-- astrona:playground:destroy -->
