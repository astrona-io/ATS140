# Log In And Push To A Registry

Most registries do not let anyone upload images. Docker Hub, the registries of cloud providers and the registry of your company all ask who you are before they accept a push. This part shows what that refusal looks like, how `docker login` stores your credentials, and how `docker push` uploads the image.

## The registry asks for a login

The lab registry runs the `registry:3.1.2` image, the open-source registry server from the Distribution project. It is set up with htpasswd authentication: a file with user names and bcrypt password hashes. Every registry answers on the path `/v2/`. Without a login, this one answers with the HTTP status 401 Unauthorized:

```sh
curl -s -o /dev/null -w '%{http_code}\n' http://localhost:5000/v2/
```

```text
401
```

A push without a login fails in the same way. The Docker CLI asks Docker Engine to push, and the registry refuses:

```sh
docker push localhost:5000/notes:1.0
```

```text
The push refers to repository [localhost:5000/notes]
44136fa355b3: Waiting
push access denied, repository does not exist or may require authorization: authorization failed: no basic auth credentials
```

`no basic auth credentials` means that Docker had no user name and password for `localhost:5000`. The message lists two causes, but here the repository is fine; only the login is missing.

## docker login

`docker login` asks for a user name and a password and checks them against the registry. Give it the registry host; without one, it logs in to Docker Hub. In the playground the user is `learner` and the password is `practice-140`:

```sh
docker login localhost:5000
```

Docker asks for `Username:` and then `Password:`; the password is not shown while you type. After a correct login it prints:

```text
Login Succeeded

WARNING! Your credentials are stored unencrypted in '/home/student/.docker/config.json'.
Configure a credential helper to remove this warning. See
https://docs.docker.com/go/credential-store/
```

The Docker CLI stored the login in your own `~/.docker/config.json`, not in Docker Engine. The warning is real: the value is only Base64-encoded, which anyone can decode. Look at it:

```sh
cat ~/.docker/config.json
```

```text
{
	"auths": {
		"localhost:5000": {
			"auth": "bGVhcm5lcjpwcmFjdGljZS0xNDA="
		}
	}
}
```

`bGVhcm5lcjpwcmFjdGljZS0xNDA=` decodes to `learner:practice-140`. On a shared or production machine, use a credential helper, which keeps the password in the system's key store. In scripts, pass the password on standard input with `--password-stdin` instead of typing it, so it does not land in the shell history.

## docker push

With the login in place, push again:

```sh
docker push localhost:5000/notes:1.0
```

```text
The push refers to repository [localhost:5000/notes]
44136fa355b3: Pushed
4acdf555d3c1: Pushed
b90627b8f429: Pushed
035563a816bc: Pushed
1fe4c01dbbfe: Pushed
8b7018871fc0: Pushed
80be1286becf: Pushed
fb5b8b427747: Pushed
b7b7681a13d1: Pushed
93643a29ec78: Pushed
0fff4cc78b5a: Pushed
1.0: digest: sha256:7761615aa216aab3d22a3773de1dbd44edcc1081b213c054eaadf6e04da10128 size: 856
```

The `Waiting` lines are left out. Docker Engine uploaded every layer and manifest the registry did not have yet: the nginx base layers, your `COPY` layer, the config and the attestation. The last line is the digest of what the registry now stores under the tag `1.0`. It is the same as the image ID, so the registry holds exactly your image.

The registry has an HTTP API that lists repositories and tags. `curl -u` sends the user name and password:

```sh
curl -s -u learner:practice-140 http://localhost:5000/v2/_catalog
curl -s -u learner:practice-140 http://localhost:5000/v2/notes/tags/list
```

```text
{"repositories":["notes"]}
{"name":"notes","tags":["1.0"]}
```

The image is in the registry. `docker logout localhost:5000` removes the stored login when you no longer need it. You now know how to log in and push; the open question is whether another machine can get the image back by its name alone.

## Common pitfalls

> [!WARNING]
> - `docker login` without a host logs in to Docker Hub. Name the registry: `docker login localhost:5000`.
> - The login belongs to the user who ran it. `sudo docker push` reads root's `/root/.docker/config.json`, which has no login.
> - A push needs the registry name in the image name. Tag first, then push.
> - Never put a real password in a command line or a shared file. Use `--password-stdin` in scripts.
