"""Executa os módulos reais fora do Studio. As adaptações ficam num diretório temporário."""
from pathlib import Path
import re, subprocess, tempfile
ROOT=Path(__file__).resolve().parents[1]

def run_luau(script,cli='luau',prefix='',prepare=None,capture=False,fixtures=None):
    with tempfile.TemporaryDirectory() as tmp:
        d=Path(tmp)
        for p in (ROOT/'Fonte').glob('*.luau'):
            code=re.sub(r'require\(script\.Parent\.(\w+)\)',r'require("./\1")',p.read_text(encoding='utf8'))
            if prepare: code=prepare(p.stem,code)
            (d/p.name).write_text(prefix+code,encoding='utf8')
        for name,source in (fixtures or {}).items():
            fixture=d/(name+".luau")
            assert fixture.parent==d and not fixture.exists()
            fixture.write_text(prefix+source,encoding="utf8")
        run=d/'run.luau'
        run.write_text(prefix+script,encoding='utf8')
        return subprocess.run(([cli,'run'] if cli=='lune' else [cli])+[str(run)],check=True,cwd=ROOT,capture_output=capture,text=True).stdout
