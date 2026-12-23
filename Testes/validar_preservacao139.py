"""Confirm authority, graphics/rigs and approved v138 animations stay unchanged."""
from pathlib import Path
import json, sys
now=Path(__file__).resolve().parents[1]
old=Path(sys.argv[1]).resolve()
protected_dirs=('Modelos3D','ModelosTropa')
for d in protected_dirs:
    for p in (old/d).rglob('*'):
        if p.is_file(): assert p.read_bytes()==(now/p.relative_to(old)).read_bytes(),p
for p in (old/'Originais3D').rglob('*'):
    if p.is_file() and p.suffix.lower() in ('.glb','.obj','.blend','.fbx','.stl'):
        assert p.read_bytes()==(now/p.relative_to(old)).read_bytes(),p
for n in ('AcaoCorporal138','AnimNaruto138','AnimGaara138','AnimHaku138','AnimShukaku138','AnimTsunade138','Cabelos','RigTropa','Originais','OriginaisDados','Movimentos','Efeitos3D','ImpactoFX','CardCatalog','Regras','MatchRPC','Types','Config','Mundos','Suporte','Combate','Habilidades','SageDados','SageLocal'):
    p=Path('Fonte')/(n+'.luau')
    assert (old/p).read_bytes()==(now/p).read_bytes(),p
for name,spec in json.loads((old/'IMPORTS.json').read_text()).items():
    if 'Servidor' in name:
        assert (old/name).read_bytes()==(now/name).read_bytes()
        for entry in spec['scripts']:
            rel=Path('Fonte')/entry['source']
            assert (old/rel).read_bytes()==(now/rel).read_bytes(),rel
print('Modelos atuais, fontes aprovadas v138, servidor, dano, regras, tempos e efeitos preservados.')
