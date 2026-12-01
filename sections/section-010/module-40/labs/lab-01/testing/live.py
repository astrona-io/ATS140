OLD = 'site-140-0401:1.0'
NEW = 'site-140-0401:2.0'

def has_node(image):
    found = docker('run', '--rm', '--entrypoint', 'sh', image, '-c', 'command -v node || true', success=False, timeout=60)
    assert found.returncode == 0, f'{image} has no shell to check'
    return bool(found.stdout.strip())

# The new image is less than half the size of the old one, without node.
if wants('multi-stage-image'):
    old = inspect('image', OLD)
    new = inspect('image', NEW)
    assert has_node(OLD), f'{OLD} is not the single-stage Node.js image any more'
    assert new['Size'] * 2 < old['Size'], f'{NEW} is {new["Size"]} bytes, not less than half of {OLD} ({old["Size"]} bytes)'
    assert not has_node(NEW), f'{NEW} still contains node'

# The container serves the generated page from the new image.
if wants('site-served'):
    container = running(PREFIX)
    assert container['Config']['Image'] == NEW, f'{PREFIX} runs {container["Config"]["Image"]}, not {NEW}'
    assert container['Image'] == inspect('image', NEW)['Id'], f'{PREFIX} runs an older build of {NEW}; start it again'
    body = http_get('http://127.0.0.1:8084/')
    assert 'Built by build.js with Node.js v26.14.0' in body, 'Host port 8084 does not serve the generated page'
