# Write A Dockerfile And Build An Image

You are logged in to an Ubuntu 24.04 machine as `student`. Docker Engine runs, the image `python:3.14.10-slim` is already pulled, and `/home/student/quote-140-0101/app.py` holds a small Python web application that listens on port 8000. The machine has no internet access for builds.

1. In `/home/student/quote-140-0101/`, write a `Dockerfile` and build the image `quote-140-0101:1.0` from it. The image must be based on `python:3.14.10-slim`, use `/app` as its working directory, set the environment variable `GREETING` to `Hello from quote-140-0101`, expose port `8000/tcp`, and start the application with the exec-form command `["python", "app.py"]`.
2. The image must hold the application, unchanged, as `/app/app.py`.
3. Run a container named `quote-140-0101` from `quote-140-0101:1.0` in the background, with container port 8000 published on host port 8081.

You are done when `curl http://localhost:8081/` prints `Hello from quote-140-0101: Build once, run anywhere.`

Do not change `app.py`, and do not use another base image.
