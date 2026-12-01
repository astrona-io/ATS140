# Write A Dockerfile And Build An Image — Solution

You solve this lab with a six-line Dockerfile, one `docker build` and one `docker run`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

Look at the folder and the base image:

```sh
cd ~/quote-140-0101
ls
docker image ls python
```

```text
app.py
IMAGE                 ID             DISK USAGE   CONTENT SIZE   EXTRA
python:3.14.10-slim   f57c4c23b985        203MB           46MB
```

The folder holds only `app.py`, and the base image is already on the machine. The application reads the variable `GREETING` and listens on port 8000.

## Step 2: write the Dockerfile (check `image-config`)

In `~/quote-140-0101`, save this as `Dockerfile`:

```dockerfile
FROM python:3.14.10-slim
WORKDIR /app
COPY app.py .
ENV GREETING="Hello from quote-140-0101"
EXPOSE 8000
CMD ["python", "app.py"]
```

The value of `GREETING` has spaces, so it is in double quotes.

## Step 3: build the image (checks `image-config` and `image-files`)

Build it:

```sh
docker build -t quote-140-0101:1.0 .
```

```text
#5 [1/3] FROM docker.io/library/python:3.14.10-slim@sha256:f57c4c23b985d95deea5bc5249e2f9c8a512b4cc9d5d3fd31900cbd2f5f0a604
#5 resolve docker.io/library/python:3.14.10-slim@sha256:f57c4c23b985d95deea5bc5249e2f9c8a512b4cc9d5d3fd31900cbd2f5f0a604 0.0s done
#5 DONE 0.0s

#6 [2/3] WORKDIR /app
#6 DONE 0.0s

#7 [3/3] COPY app.py .
#7 DONE 0.0s

#8 exporting to image
#8 exporting layers 0.0s done
#8 exporting manifest sha256:b269190547344195e81b5ce3554a52a9c03abe0c9fd025e0a17c19a67930fff8 done
#8 exporting config sha256:42e1ede56a516051102a0b3f68b9e8258162390798d4fb5f00d7ce5e3b374115 done
#8 exporting attestation manifest sha256:36de411e764e4cbfa7560b2d23418cd4cb61a7a8fc2afec044965d2ae6062edd done
#8 exporting manifest list sha256:b13f53019e50011959852beae045bd56a1f4bb83377dbc2f88807cec6f9bed44 done
#8 naming to docker.io/library/quote-140-0101:1.0 done
#8 unpacking to docker.io/library/quote-140-0101:1.0 0.0s done
#8 DONE 0.1s
```

The output is shortened to the steps of your Dockerfile. Then check the result:

```sh
docker image history quote-140-0101:1.0 | head -6
```

```text
IMAGE          CREATED         CREATED BY                                      SIZE      COMMENT
b13f53019e50   2 seconds ago   CMD ["python" "app.py"]                         0B        buildkit.dockerfile.v0
<missing>      2 seconds ago   EXPOSE 8000/tcp                                 0B        buildkit.dockerfile.v0
<missing>      2 seconds ago   ENV GREETING=Hello from quote-140-0101          0B        buildkit.dockerfile.v0
<missing>      2 seconds ago   COPY app.py . # buildkit                        4.1kB     buildkit.dockerfile.v0
<missing>      2 seconds ago   WORKDIR /app                                    0B        buildkit.dockerfile.v0
```

Every instruction of your Dockerfile is in the image. `CMD` shows in exec form, and `COPY` is the only layer with a size.

## Step 4: run the container (check `container-serves`)

```sh
docker run -d --name quote-140-0101 -p 8081:8000 quote-140-0101:1.0
```

`docker run -d` prints the ID of the new container. Then check the result:

```sh
docker ps --filter name=quote-140-0101 --format '{{.Image}}  {{.Status}}  {{.Ports}}'
curl http://localhost:8081/
```

```text
quote-140-0101:1.0  Up 2 seconds  0.0.0.0:8081->8000/tcp, [::]:8081->8000/tcp
Hello from quote-140-0101: Build once, run anywhere.
```

The container runs from your image with the port published, and the answer shows that the application read `GREETING` from the image.

## Step 5: submit

Watch `astrona submit --watch` until every check is green, then stop it with Ctrl+C and grade for real:

```sh
astrona submit
```

`astrona submit` records the result and ends the attempt.
