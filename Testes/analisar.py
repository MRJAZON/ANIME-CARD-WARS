"""Verifica os tipos em cada pasta de importação com luau-lsp e as definições do Roblox."""
import argparse, json, subprocess, tempfile
from pathlib import Path
root=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('definitions',type=Path,help='globalTypes.d.luau do luau-lsp')
args=parser.parse_args()
definitions=args.definitions.resolve(strict=True)
files=set()
with tempfile.TemporaryDirectory() as tmp:
    for filename,pack in json.loads((root/'IMPORTS.json').read_text()).items():
        scripts=[dict(name=s['name'],className=s['class'],filePaths=['Fonte/'+s['source']]) for s in pack['scripts']]
        folder=dict(name=pack['folder'],className='Folder',children=scripts)
        tree=dict(name='game',className='DataModel',children=[folder])
        sourcemap=Path(tmp)/'map.json'
        sourcemap.write_text(json.dumps(tree))
        paths=[s['filePaths'][0] for s in scripts]
        subprocess.run(['luau-lsp','analyze','--sourcemap',str(sourcemap),'--definitions','@roblox='+str(definitions),
                        '--platform','roblox',*paths],cwd=root,check=True)
        print(filename,len(paths),'scripts analisados')
        files.update(paths)
# Mesa.server é um auxiliar opcional para experiências independentes, fora dos pacotes.
aux='Fonte/Mesa.server.luau'
subprocess.run(['luau-lsp','analyze','--definitions','@roblox='+str(definitions),'--platform','roblox',aux],cwd=root,check=True)
files.add(aux)
assert files==set('Fonte/'+p.name for p in (root/'Fonte').glob('*.luau'))
print(len(files),'fontes distintos')
