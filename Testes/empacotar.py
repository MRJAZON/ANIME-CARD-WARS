"""Regenera imports da versão atual e empacota o repositório (sem .git)."""
from pathlib import Path
import json,zipfile,subprocess,sys,re
root=Path(__file__).resolve().parent.parent
subprocess.check_call([sys.executable,str(root/'Testes/manifesto.py'),'--check'])
subprocess.check_call([sys.executable,str(root/'Testes/build_imports.py')])
subprocess.check_call([sys.executable,str(root/'Testes/build_imports.py'),'--check'])
spec=json.loads((root/'IMPORTS.json').read_text());version=re.search(r'-v(\d+)\.rbxmx',next(k for k in spec if 'Arena3D' in k)).group(1)
subprocess.check_call([sys.executable,str(root/"Testes/validar_partida135.py")])
name=root.parent/f'AnimeCarss-v{version}-Fontes.zip'
with zipfile.ZipFile(name,'w',zipfile.ZIP_DEFLATED,compresslevel=8) as z:
 for f in sorted(root.rglob('*')):
  if f.is_file() and not any(p in ('.git','__pycache__','.venv') for p in f.relative_to(root).parts): z.write(f,f.relative_to(root))
with zipfile.ZipFile(name) as z:assert z.testzip() is None;print(name,len(z.namelist()),'arquivos')
