# Push An Image And Pull It On A Clean Host — Solution

You solve this lab with a login, a build, a tag, a push, a removal, a pull and a run. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

```sh
cd ~/notes-140-0201
ls -1
docker ps --format '{{.Names}}  {{.Image}}'
curl -s -o /dev/null -w '%{http_code}\n' http://localhost:5000/v2/
```

```text
Dockerfile
index.html
registry  registry:3.1.2
401
```

The registry runs and answers `401` without a login.

## Step 2: log in (check `logged-in`)

Log in as `student`, without `sudo`. `--password-stdin` keeps the password out of the shell history:

```sh
echo push-140-0201 | docker login localhost:5000 -u builder --password-stdin
```

```text
WARNING! Your credentials are stored unencrypted in '/home/student/.docker/config.json'.
Configure a credential helper to remove this warning. See
https://docs.docker.com/go/credential-store/

Login Succeeded
```

Typing `docker login localhost:5000` and answering the prompts works too.

## Step 3: build, tag and push (check `pushed`)

```sh
docker build -t notes-140-0201:1.0 .
docker tag notes-140-0201:1.0 localhost:5000/notes-140-0201:1.0
docker push localhost:5000/notes-140-0201:1.0
```

The end of the push output:

```text
The push refers to repository [localhost:5000/notes-140-0201]
a0c742e0e41c: Pushed
44136fa355b3: Pushed
b90627b8f429: Pushed
035563a816bc: Pushed
8b7018871fc0: Pushed
80be1286becf: Pushed
fb5b8b427747: Pushed
b7b7681a13d1: Pushed
1fe4c01dbbfe: Pushed
f0252f3d8bef: Pushed
93643a29ec78: Pushed
1.0: digest: sha256:1f386079ff62769d987f26d4c00d9acbbe4c1f4cbc9a165d0d74410a08ed2e25 size: 856
```

The build output and the `Waiting` lines are left out, and your digest is different. Check the registry:

```sh
curl -s -u builder:push-140-0201 http://localhost:5000/v2/notes-140-0201/tags/list
```

```text
{"name":"notes-140-0201","tags":["1.0"]}
```

## Step 4: remove the local copy and pull it back (check `pulled-and-running`)

```sh
docker image rm notes-140-0201:1.0 localhost:5000/notes-140-0201:1.0
```

```text
Untagged: notes-140-0201:1.0
Untagged: localhost:5000/notes-140-0201:1.0
Deleted: sha256:1f386079ff62769d987f26d4c00d9acbbe4c1f4cbc9a165d0d74410a08ed2e25
```

The `Deleted` line shows that the image itself is gone, not only a name. Pull it back:

```sh
docker pull localhost:5000/notes-140-0201:1.0
```

```text
1.0: Pulling from notes-140-0201
...
Digest: sha256:1f386079ff62769d987f26d4c00d9acbbe4c1f4cbc9a165d0d74410a08ed2e25
Status: Downloaded newer image for localhost:5000/notes-140-0201:1.0
localhost:5000/notes-140-0201:1.0
```

The layer lines are left out. The digest is the same one `docker push` printed.

## Step 5: run the pulled image (check `pulled-and-running`)

```sh
docker run -d --name notes-140-0201 -p 8082:80 localhost:5000/notes-140-0201:1.0
docker ps --filter name=notes-140-0201 --format '{{.Image}}  {{.Status}}'
curl http://localhost:8082/
```

```text
localhost:5000/notes-140-0201:1.0  Up 1 second
<!doctype html>
<html>
  <head><title>Team notes</title></head>
  <body>
    <h1>Team notes</h1>
    <p>Served from the image notes-140-0201.</p>
  </body>
</html>
```

The container ID that `docker run -d` prints is left out.

## Step 6: submit

Watch `astrona submit --watch` until every check is green, then stop it with Ctrl+C and grade for real:

```sh
astrona submit
```

`astrona submit` records the result and ends the attempt.
