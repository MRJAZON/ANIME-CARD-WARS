"""Simulações repetíveis usando o CLI Luau. Não escreve no projeto."""
from pathlib import Path
import re,subprocess,sys,tempfile
here=Path(__file__).parent
with tempfile.TemporaryDirectory() as tmp:
    d=Path(tmp)
    for p in (here.parent/'Fonte').glob('*.luau'):
        (d/p.name).write_text(re.sub(r'require\(script.Parent.(\w+)\)',r'require("./\1")',p.read_text(encoding='utf8')),encoding='utf8')
    run=d/'simular.luau'
    run.write_bytes((here/run.name).read_bytes())
    subprocess.run([sys.argv[1] if len(sys.argv)>1 else 'luau',str(run)],check=True)
