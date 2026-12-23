"""Exporta o elenco v143.3: geometria facetada, atlas com UVs e dados locais.
Gera todas as malhas com um atlas consistente e marca explícita de versão.
Cada módulo de dados fica abaixo de 200.000 bytes.
"""
from pathlib import Path
import json, re, numpy as np, trimesh
from PIL import Image
from trimesh.visual.material import PBRMaterial
from cabelos import serialize
import hair_west143, hair_rock143, hair_sky143, hair_dark143
D=Path(__file__).resolve().parent
meshes={}
for module in [hair_west143,hair_rock143,hair_sky143,hair_dark143]:
 for key,mesh in module.build().items():
  assert key not in meshes,key
  assert mesh.is_watertight and mesh.is_winding_consistent and np.isfinite(mesh.vertices).all(),key
  meshes[key]=mesh

def atlas_mesh(mesh,seed):
 # Each facet has a stable color tile (padded) and a slight longitudinal satin
 # variation. No white vertex-color dependency; same color in Viewport and world.
 pal,idx=np.unique(mesh.visual.face_colors[:,:3],axis=0,return_inverse=True)
 idx=idx.flatten();assert len(pal)<256
 tile=32;size=16*tile
 tex=np.zeros((size,size,3),np.uint8)
 u,v=np.meshgrid(np.linspace(-1,1,tile),np.linspace(-1,1,tile))
 for i,c in enumerate(pal):
  shade=1+.055*(.65*u-.4*v)+.018*np.sin(6*u+3*v+i*.7+seed)
  t=np.uint8(np.clip(c[None,None,:]*shade[:,:,None],0,255))
  y,x=divmod(i,16);tex[y*tile:(y+1)*tile,x*tile:(x+1)*tile]=t
 # Triangle corners sample interior of a tile with a generous mipmap gutter.
 xy=np.stack([idx%16,idx//16],axis=1)
 corners=np.array([[.23,.26],[.77,.34],[.46,.76]])
 uv=(xy[:,None,:]+corners[None,:,:])/16
 uv[:,:,1]=1-uv[:,:,1]
 vertices=mesh.vertices[mesh.faces].reshape(-1,3)
 faces=np.arange(len(vertices)).reshape(-1,3)
 material=PBRMaterial(baseColorTexture=Image.fromarray(tex),metallicFactor=0,roughnessFactor=.88)
 return trimesh.Trimesh(vertices,faces,visual=trimesh.visual.TextureVisuals(uv=uv.reshape(-1,2),material=material),vertex_normals=np.repeat(mesh.face_normals,3,axis=0),process=False)

scene=trimesh.Scene();meta={}
fmt=lambda v:'{'+','.join(f'{a:.6f}' for a in v)+'}'
# Mantemos os dados do modelo aprovado exatamente, não aproximamos.
def catalog(root):
 rows={}
 for path in root.glob('Cabelos143Dados[ABC].luau'):
  for line in path.read_text().splitlines():
   match=re.match(r'\s*(\w+)=\{centro=',line)
   if match:rows[match[1]]=line
 return rows
base1=D/'HistoricoCabelos143'/'v1431'
base2=D/'HistoricoCabelos143'/'v1432'
# As duas versões anteriores acompanham o projeto, ou podem ser extraídas dos
# respectivos ZIPs para as pastas acima para reproduzir a restauração exata.
old1=catalog(base1);old2=catalog(base2)
oldscene=trimesh.load(D/'Cabelos143'/'AnimeCarss-Cabelos-v143.glb',force='scene',process=False)
oldmetadata=json.loads((base1/'manifesto.json').read_text())
prior2=json.loads((base2/'manifesto.json').read_text())
restore={'KillerBeeShippuden','JirayaClassico','KaguyaOtsutsuki'}
preserve={'Tobi','SasoriMarionnette'}
records=[]
for i,(key,m) in enumerate(meshes.items()):
 if key in preserve:
  records.append(old2[key]);meta[key]={**prior2[key],'preservado':True,'importar':False};continue
 if key in restore:
  # A cópia textual contém a mesma quantização e as mesmas cores da versão aprovada.
  records.append(old1[key]);meta[key]={**oldmetadata[key],'restaurado':True,'importar':True}
  local=oldscene.geometry['Hair_'+key].copy()
  assert np.allclose(local.extents,meta[key]['dimensoes'],atol=1e-5)
 else:
  center,size,n,pal,b64=serialize(m)
  row=f' {key}={{centro={fmt(center)},size={fmt(size)},n={n},cores="{pal}",dados="{b64}"}},'
  local=atlas_mesh(m,1433+i);local.vertices-=center
  records.append(row)
  meta[key]={'triangulos':len(m.faces),'vertices':n,'cores':len(pal)//6,'centro':center.tolist(),'dimensoes':size.tolist(),'remodelado':True,'importar':True}
 offset=np.array([i%5*3.,0,i//5*3.])
 name='ACW1433_Hair_'+key
 scene.add_geometry(local,geom_name=name,node_name=name,transform=trimesh.transformations.translation_matrix(offset))
 meta[key]['layout']=offset.tolist()
for name,pos in [('ACW1433_Origin',[0,0,10]),('ACW1433_Front',[0,0,12]),('ACW1433_Up',[0,2,10]),('ACW1433_Right',[2,0,10])]:
 # Referências grandes, fechadas, com UV e atlas: importador não deve omiti-las.
 marker=trimesh.creation.box([.38,.38,.38]);marker.visual.face_colors=[234,125,24,255]
 m=atlas_mesh(marker,5)
 scene.add_geometry(m,geom_name=name,node_name=name,transform=trimesh.transformations.translation_matrix(pos))
dest=D/'Cabelos143';dest.mkdir(exist_ok=True)
scene.export(dest/'AnimeCarss-Cabelos-v1433.glb',include_normals=True)
(dest/'manifesto.json').write_text(json.dumps(meta,indent=2,ensure_ascii=False)+'\n')
groups=[records[:5],records[5:8],records[8:]]
names=['Cabelos143DadosA','Cabelos143DadosB','Cabelos143DadosC']
for name,rows in zip(names,groups):
 code='\n'.join(['--!strict','-- Dados de cabelos v143.3 (parte independente; limite do Roblox Studio).','return {',*rows,'} :: {[string]:{centro:{number},size:{number},n:number,cores:string,dados:string}}'])+'\n'
 # Fail before creating oversized source; patch must remain assignable.
 assert len(code.encode())<200000,(name,len(code.encode()))
 (D.parent/'Fonte'/(name+'.luau')).write_text(code)
print(json.dumps({k:(v['triangulos'],v['cores'],v.get('restaurado',False)) for k,v in meta.items()},ensure_ascii=False))
