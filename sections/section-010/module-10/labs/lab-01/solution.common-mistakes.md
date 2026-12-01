---
title: Common Mistakes
order: 2
summary: What the checks reject and how to fix it.
---

# Common Mistakes

**`CMD python app.py`.** This is shell form. The image stores `["/bin/sh","-c","python app.py"]`, and the check `image-config` wants `["python","app.py"]`. Write the exec form, rebuild, and start the container again.

**`ENV GREETING=Hello from quote-140-0101` without quotes.** Docker reads `ENV` with spaces as several `key=value` pairs, and the build stops with `Syntax error - can't find = in "from". Must be of the form: name=value`. Put the value in double quotes.

**Building in the wrong folder.** `docker build -t quote-140-0101:1.0 .` must run in `~/quote-140-0101`. In another folder, the build does not find the Dockerfile, or `COPY` does not find `app.py`.

**The container still runs the old image.** A new build moves the tag, but a running container keeps the image it started from. Remove the container with `docker rm -f quote-140-0101` and run it again after every rebuild.

**`-p 8000:8081`.** The order is host port first, container port second. The application listens on 8000 inside the container, so the option is `-p 8081:8000`.

**`pip install` in the Dockerfile.** The application needs nothing extra, and the machine has no internet access for builds. Leave `RUN` out.
