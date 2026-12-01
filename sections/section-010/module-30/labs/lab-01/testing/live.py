import re

FOLDER = STUDENT / 'api-140-0301'
IMAGE = 'api-140-0301:2.0'

# The ignore file names the three paths.
if wants('dockerignore'):
    text = read_file(FOLDER / '.dockerignore')
    entries = set()
    for line in text.splitlines():
        line = line.strip()
        if line and not line.startswith('#'):
            entries.add(line.removeprefix('./').removeprefix('**/').strip('/'))
    missing = [name for name in ('node_modules', '.env', 'logs') if name not in entries]
    assert not missing, f'.dockerignore does not leave out {", ".join(missing)}'

# A copy of the folder is built, server.js changed, and built again:
# the RUN step with prepare.js must come from the cache.
if wants('cache-order'):
    source = read_file(FOLDER / 'prepare.js')
    assert 'deps.txt' in source, 'prepare.js in api-140-0301 was changed'
    work = run(['mktemp', '-d']).stdout.strip()
    try:
        run(['cp', '-a', f'{FOLDER}/.', work])
        first = docker('build', '--progress=plain', '-t', 'cachecheck-140-0301', work, success=False, timeout=180)
        assert first.returncode == 0, 'The Dockerfile in api-140-0301 does not build'
        run(['sh', '-c', 'echo "// cache check" >> "$1/server.js"', 'sh', work])
        second = docker('build', '--progress=plain', '-t', 'cachecheck-140-0301', work, success=False, timeout=180)
        assert second.returncode == 0, 'The Dockerfile in api-140-0301 does not build after a change to server.js'
        output = second.stdout + second.stderr
        steps = re.findall(r'^#(\d+) \[[^\]]*\] RUN .*prepare\.js', output, re.M)
        assert steps, 'The Dockerfile has no RUN step that runs prepare.js'
        for step in steps:
            assert re.search(rf'^#{step} CACHED$', output, re.M), 'After a change to server.js, RUN node prepare.js runs again'
    finally:
        docker('image', 'rm', '-f', 'cachecheck-140-0301', success=False)
        run(['rm', '-rf', work], success=False)

# The built image has the application but none of the junk.
if wants('image-clean'):
    assert exists('image', IMAGE), f'Missing image {IMAGE}'
    listing = docker('run', '--rm', '--entrypoint', 'ls', IMAGE, '-A', '/app', success=False, timeout=60)
    assert listing.returncode == 0, f'{IMAGE} has no /app folder'
    names = set(listing.stdout.split())
    for name in ('server.js', 'deps.txt'):
        assert name in names, f'/app in {IMAGE} has no {name}'
    leaked = [name for name in ('.env', 'logs', 'node_modules') if name in names]
    assert not leaked, f'/app in {IMAGE} still holds {", ".join(leaked)}'
