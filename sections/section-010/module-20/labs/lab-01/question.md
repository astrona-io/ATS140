# Push An Image And Pull It On A Clean Host

You are logged in to an Ubuntu 24.04 machine as `student`. Docker Engine runs, a lab registry listens on `localhost:5000` and accepts the user `builder` with the password `push-140-0201`, and `/home/student/notes-140-0201/` holds a Dockerfile and `index.html` for the already pulled image `nginx:1.30.8-alpine`.

1. Log in to the registry `localhost:5000` as `builder`, as the user `student`.
2. Build the image `notes-140-0201:1.0` from `/home/student/notes-140-0201/`, tag it as `localhost:5000/notes-140-0201:1.0` and push it to the registry.
3. Remove both local names so that the image is gone from this host, pull `localhost:5000/notes-140-0201:1.0` back from the registry, and run a container named `notes-140-0201` from it in the background, with container port 80 published on host port 8082.

You are done when `curl http://localhost:8082/` shows `Served from the image notes-140-0201.` and the running image is the one stored in the registry.

Do not change the Dockerfile or `index.html`, and do not stop or change the container `registry`.
