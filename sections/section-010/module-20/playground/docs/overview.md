---
title: "Guided Practice: Tag, Push And Pull Images"
---
# Guided Practice: Tag, Push And Pull Images

Work in the playground terminal. It is a shell inside an Ubuntu 24.04 virtual machine, logged in as `student`, who runs `docker` without `sudo`. Nothing here is graded, and you can break and retry as often as you like.

## Starting state

A lab registry runs in the container `registry` on `localhost:5000`. It asks for a login: the user is `learner` and the password is `practice-140`. The folder `~/notes` holds a Dockerfile and `index.html`. Check it:

```sh
docker ps --format '{{.Names}}  {{.Image}}  {{.Ports}}'
curl -s -o /dev/null -w '%{http_code}\n' http://localhost:5000/v2/
ls ~/notes
```

The registry container runs, the registry answers `401` without a login, and the folder holds `Dockerfile` and `index.html`. Do not remove the container `registry`; the exercises need it.

## Suggested exercises

1. Build `notes:1.0` in `~/notes`, then tag it as `localhost:5000/notes:1.0`. Compare the IDs of both names.
2. Push it before you log in and read the error. Then run `docker login localhost:5000`, read `~/.docker/config.json`, and push again.
3. List the registry with `curl -s -u learner:practice-140 http://localhost:5000/v2/_catalog` and the tags of `notes`.
4. Remove both local names, pull `localhost:5000/notes:1.0` back, and compare the digest with the one `docker push` printed.
5. Run the pulled image with `-p 8080:80` and open the page with `curl`.
6. Change `index.html`, build and push `localhost:5000/notes:1.1`, and list the tags again.
7. Run `docker logout localhost:5000` and try a pull. Remove your containers and images when you are done.
