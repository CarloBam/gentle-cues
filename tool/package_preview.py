"""Run with Python 3 after flutter build web --release --no-web-resources-cdn."""
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

project = Path(__file__).resolve().parents[1]
web = project / 'build' / 'web'
assert (web / 'main.dart.js').is_file()
folder = project / 'build' / 'pc'
folder.mkdir(parents=True, exist_ok=True)
with ZipFile(folder/'GentleCues.pyz', 'w', ZIP_DEFLATED, compresslevel=5) as z:
    z.write(project/'tool'/'preview_server.py', '__main__.py')
    for p in web.rglob('*'):
        if p.is_file() and p.suffix not in {'.map','.symbols'} and not p.name.startswith('.'):
            z.write(p, p.relative_to(web).as_posix())
(folder/'Open Gentle Cues.cmd').write_text('@echo off\ntitle Gentle Cues\npython -I "%~dp0GentleCues.pyz"\nif errorlevel 1 pause\n', encoding='ascii')
