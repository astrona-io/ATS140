# Summary

BuildKit stores the result of each build step in the build cache and reuses it when the step's key is unchanged. The key covers the parent layer, the instruction text, and for `COPY` a checksum of the copied files. The output marks a reused step `CACHED` and a step that ran `DONE`. Because each step builds on the one before it, a step that misses the cache makes every later step run again, even if those steps do not use the changed file. `docker build --no-cache` ignores the cache on purpose.

The order of instructions decides how much of the cache survives a change. Copy the dependency list first, run the slow install step, and copy the source code afterwards. A code change then breaks the cache only at the last `COPY`, while a change to the dependency list still runs the install again.

`COPY . .` copies everything in the build context, including secrets, logs and local packages. A `.dockerignore` file in the root of the context lists paths that the CLI leaves out before it sends the context. Ignored files never reach Docker Engine, so no layer can hold them, and changes to them no longer break the cache. Removing a file with `RUN rm` in a later step does not remove it from the earlier layer.

Key facts to remember:

- One cache miss makes every later step run again.
- Put slow steps before the copy of code that changes often.
- `.dockerignore` must sit in the root of the build context.
- `RUN` steps are cached by their text, not by what they download.

<!-- astrona:playground:destroy -->
