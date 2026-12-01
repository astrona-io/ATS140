---
title: Why Each Step Works
order: 1
summary: What each Dockerfile instruction adds to the image, and how the checks read it.
---

# Why Each Step Works

**`FROM python:3.14.10-slim`.** The base image brings Python 3.14 and its layers. The check `image-config` compares the first layers of your image with the layers of `python:3.14.10-slim`, so another base image fails even if Python is in it.

**`WORKDIR /app` before `COPY app.py .`.** `WORKDIR` creates `/app` and makes it the working directory, so the `.` in `COPY` means `/app`. The check `image-files` runs a short container from your image and compares `/app/app.py` with the file in your folder.

**`ENV GREETING="Hello from quote-140-0101"`.** The quotes keep the spaces in one value. The image config stores `GREETING=Hello from quote-140-0101`, and every container from the image starts with it.

**`EXPOSE 8000`.** It records `8000/tcp` in the config. It does not publish anything; `-p 8081:8000` on `docker run` does that.

**`CMD ["python", "app.py"]`.** The exec form stores exactly the list `["python","app.py"]`. Shell form would store `["/bin/sh","-c","python app.py"]`, which the check rejects.

**`-p 8081:8000`.** The application listens on port 8000 inside the container. Docker Engine forwards host port 8081 to it, so `curl http://localhost:8081/` reaches the application.
