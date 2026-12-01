import base64

NAME = 'localhost:5000/notes-140-0201:1.0'
LOGIN = 'Basic ' + base64.b64encode(b'builder:push-140-0201').decode()
ACCEPT = ', '.join([
    'application/vnd.oci.image.index.v1+json',
    'application/vnd.docker.distribution.manifest.list.v2+json',
    'application/vnd.oci.image.manifest.v1+json',
    'application/vnd.docker.distribution.manifest.v2+json',
])

def registry(path, method='GET'):
    """Ask the lab registry with the builder login; None when it fails."""
    request = urllib.request.Request(
        'http://127.0.0.1:5000' + path, method=method,
        headers={'Authorization': LOGIN, 'Accept': ACCEPT})
    try:
        with urllib.request.urlopen(request, timeout=5) as response:
            return response.headers, response.read().decode(errors='replace')
    except OSError:
        return None

# student's own Docker config holds a login for localhost:5000.
if wants('logged-in'):
    config = json.loads(read_file(STUDENT / '.docker' / 'config.json'))
    entry = (config.get('auths') or {}).get('localhost:5000') or {}
    assert entry.get('auth'), 'student is not logged in to localhost:5000'
    user = base64.b64decode(entry['auth']).decode(errors='replace').split(':', 1)[0]
    assert user == 'builder', f'student is logged in to localhost:5000 as {user}, not builder'

# The registry lists the tag 1.0 of notes-140-0201.
if wants('pushed'):
    answer = registry('/v2/notes-140-0201/tags/list')
    assert answer, 'The lab registry has no repository notes-140-0201'
    tags = json.loads(answer[1]).get('tags') or []
    assert '1.0' in tags, f'notes-140-0201 in the lab registry has the tags {tags}, not 1.0'

# The running container uses the image pulled from the registry.
if wants('pulled-and-running'):
    container = running(PREFIX)
    assert container['Config']['Image'] == NAME, f'{PREFIX} runs {container["Config"]["Image"]}, not {NAME}'
    assert not exists('image', 'notes-140-0201:1.0'), 'notes-140-0201:1.0 is still on this machine; remove the local copy before the pull'
    answer = registry('/v2/notes-140-0201/manifests/1.0', method='HEAD')
    assert answer, 'The lab registry has no notes-140-0201:1.0'
    digest = answer[0].get('Docker-Content-Digest')
    image = inspect('image', NAME)
    assert f'localhost:5000/notes-140-0201@{digest}' in (image.get('RepoDigests') or []), f'{NAME} on this machine was not pulled from the lab registry'
    assert container['Image'] == image['Id'], f'{PREFIX} does not run the pulled {NAME}'
    body = http_get('http://127.0.0.1:8082/')
    assert 'Served from the image notes-140-0201.' in body, 'Host port 8082 does not serve the notes-140-0201 page'
