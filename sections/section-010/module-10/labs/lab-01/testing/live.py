IMAGE = 'quote-140-0101:1.0'

# The settings of the image and its python:3.14.10-slim base layers.
if wants('image-config'):
    image = inspect('image', IMAGE)
    config = image.get('Config') or {}
    assert config.get('WorkingDir') == '/app', f'The working directory of {IMAGE} is {config.get("WorkingDir")!r}, not /app'
    assert config.get('Cmd') == ['python', 'app.py'], f'The command of {IMAGE} is {config.get("Cmd")}, not ["python", "app.py"]'
    assert not config.get('Entrypoint'), f'{IMAGE} sets an ENTRYPOINT; the task asks for CMD only'
    assert '8000/tcp' in (config.get('ExposedPorts') or {}), f'{IMAGE} does not expose 8000/tcp'
    assert 'GREETING=Hello from quote-140-0101' in (config.get('Env') or []), f'{IMAGE} does not set GREETING=Hello from quote-140-0101'
    base = inspect('image', 'python:3.14.10-slim')['RootFS']['Layers']
    layers = image['RootFS']['Layers']
    assert layers[:len(base)] == base, f'{IMAGE} is not built on python:3.14.10-slim'

# app.py is in the image, unchanged, as /app/app.py.
if wants('image-files'):
    assert exists('image', IMAGE), f'Missing image {IMAGE}'
    source = read_file(STUDENT / 'quote-140-0101' / 'app.py')
    assert "QUOTE = 'Build once, run anywhere.'" in source, 'app.py in quote-140-0101 was changed'
    copied = docker('run', '--rm', '--entrypoint', 'cat', IMAGE, '/app/app.py', success=False, timeout=60)
    assert copied.returncode == 0, f'{IMAGE} has no /app/app.py'
    assert copied.stdout.strip() == source.strip(), f'/app/app.py in {IMAGE} is not the app.py of quote-140-0101'

# The container runs this image and answers on host port 8081.
if wants('container-serves'):
    container = running(PREFIX)
    assert container['Config']['Image'] == IMAGE, f'{PREFIX} runs {container["Config"]["Image"]}, not {IMAGE}'
    assert container['Image'] == inspect('image', IMAGE)['Id'], f'{PREFIX} runs an older build of {IMAGE}; start it again'
    body = http_get('http://127.0.0.1:8081/')
    assert 'Hello from quote-140-0101: Build once, run anywhere.' in body, f'Host port 8081 answers {body.strip()!r}'
