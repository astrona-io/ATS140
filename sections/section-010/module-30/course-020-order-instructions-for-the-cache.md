# Order Instructions For The Cache

In the last part, a one-line change in `server.js` made the five-second `RUN` step run again. In a real project that step installs dependencies and takes minutes. The fix is not a new tool but a different order of instructions: copy what the slow step needs, run it, and copy the rest of the code afterwards.

## Split the COPY

`prepare.js` needs only `package.json` and itself. Copy those two files first, run the slow step, and copy everything else last. In `~/api`, replace the content of `Dockerfile` with this:

```dockerfile
FROM node:26.14.0-alpine
WORKDIR /app
COPY package.json prepare.js ./
RUN node prepare.js
COPY . .
EXPOSE 3000
CMD ["node", "server.js"]
```

The first `COPY` lists two files and a destination folder; the destination ends in `/`. The build now has five steps. Build it once as `api:2.0`, so the slow step has run and is stored:

```sh
docker build -t api:2.0 .
```

## A code change with the new order

Change `server.js` again and rebuild:

```sh
echo '// changed again' >> server.js
docker build -t api:2.0 .
```

```text
#6 [3/5] COPY package.json prepare.js ./
#6 CACHED

#7 [2/5] WORKDIR /app
#7 CACHED

#8 [4/5] RUN node prepare.js
#8 CACHED

#9 [5/5] COPY . .
#9 DONE 0.0s
```

The output is shortened to the Dockerfile steps after `FROM`. `package.json` and `prepare.js` did not change, so the first `COPY` and the slow `RUN` are `CACHED`. Only the last `COPY` ran, and the build took a second instead of five. A change to `package.json` would still run `prepare.js` again, which is right, because the dependencies changed.

## The rule

Put instructions whose inputs change rarely near the top, and instructions whose inputs change often near the bottom. For most applications the order is:

1. `FROM` and system setup;
2. copy the dependency list, such as `package.json` and `package-lock.json` or `requirements.txt`;
3. install the dependencies with `RUN`;
4. copy the source code;
5. `EXPOSE`, `ENV` and `CMD`, which only change settings.

Check that the application still works:

```sh
docker run -d --name api -p 3000:3000 api:2.0
curl http://localhost:3000/
docker rm -f api
```

```text
api is up (prepared api@1.0.0)
```

The container ID that `docker run -d` prints is left out. The new order gives the same application with faster rebuilds. The image still holds files you did not want, which the next part fixes.

## Common pitfalls

> [!WARNING]
> - `COPY . .` before the install step undoes the order. Copy only the files the step needs.
> - A `COPY` with several sources needs a destination that ends in `/`, or the build fails.
> - The order does not help if a file that changes every time, such as a log, is among the first copied files. Keep such files out of the context.
