"""Confira o ZIP entregue. O segundo argumento opcional é o ZIP de origem v111, v120, v131 ou v132."""
import argparse,json,hashlib,re,zipfile,io
from pathlib import Path
from PIL import Image
from offline import ROOT
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument("zip",type=Path)
parser.add_argument("origem",type=Path,nargs="?")
args=parser.parse_args()
def digest(b):return hashlib.sha256(b).hexdigest()
with zipfile.ZipFile(args.zip) as z:
 names=set(z.namelist())
 assert len(names)==len(z.namelist()) and z.testzip() is None
 paths={p.relative_to(ROOT).as_posix() for p in ROOT.rglob('*') if p.is_file() and not set(p.relative_to(ROOT).parts)&{'.git','__pycache__','.venv'}}
 assert names==paths,paths^names
 for name in sorted(names):assert z.read(name)==(ROOT/name).read_bytes(),name
 print(len(names),'arquivos conferidos integralmente. Sem divergência de CRC ou conteúdo.')
 for file,pack in json.loads(z.read('IMPORTS.json')).items():
  assert file in names
  for s in pack['scripts']:assert 'Fonte/'+s['source'] in names
 models=json.loads(z.read('MODELOS.json'))
 assert len(models)==15 and sum(f['modeloIncluido'] for f in models)==15
 sage=next(f for f in models if f['chave']=='NarutoSage')
 for item in models:
  assert digest(z.read(item['original']))==item['sha256']
  assert item['previa'] in names
 assert digest(z.read(sage['original']))==sage['sha256']
 assert sage['importacao'] in names and 'ModelosTropa/Naruto_Sage_R6.blend' in names
 assert len([n for n in names if n.startswith('ArteHUD/') and n.endswith('.svg')])==25
 for name in sorted(names):
  if name.startswith('ArteHUD/') and name.endswith('.svg'):
   with Image.open(io.BytesIO(z.read(name[:-4]+'.png'))) as im:assert im.mode=='RGBA'
 for doc in ['GUIA.md','docs/MODELOS.md','docs/REVISAO_3D.md','docs/RELATORIO_HUD.md','docs/RELATORIO_ESTUDIO.md','docs/PARTIDA_V135.md','docs/IDENTIDADE_VISUAL.md']:
  for ref in re.findall(r'\]\(([^)]+)\)',z.read(doc).decode()):
   if '://' in ref: continue
   dest=(ROOT/Path(doc).parent/ref.split('#')[0]).resolve().relative_to(ROOT)
   assert dest.as_posix() in names,(doc,ref)
 print('Pacotes, 15 fichas, GLB, Blender, 25 pares SVG/PNG e links dos documentos atuais conferidos.')
 if args.origem:
  with zipfile.ZipFile(args.origem) as old:
   originals={p for p in old.namelist() if not p.endswith('/')}
   assert len(originals) in (197,286,350,355,360,389) and old.testzip() is None
   for name in originals:
    assert re.sub(r'-v(111|120|131|132|133|134)\.rbxmx$', '-v135.rbxmx', name).replace('Testes/validar_partida132.py','Testes/validar_partida135.py').replace('Testes/validar_partida133.py','Testes/validar_partida135.py').replace('Testes/validar_partida134.py','Testes/validar_partida135.py').replace('AnimeCarss-Cabelos-v134.glb','AnimeCarss-Cabelos-v135.glb') in names,name
   preserved={p for p in originals&names if old.read(p)==z.read(p)}
   for n in ['Regras','CardCatalog','Cinematica','CameraAtaque','Rasengan','AtaquesAnime','MatchRPC','Elenco','Config','MatchState','BotAI','Habilidades','ProtocoloDuelo']:
    assert 'Fonte/'+n+'.luau' in preserved,n
   assert all(n in preserved for n in originals if n.startswith(('ArteArena/','Audio/','Modelos3D/')))
   print(len(originals),'arquivos de origem representados,',len(preserved),'idênticos byte a byte.')
