"""Paletas texturizadas v137. Geometria original de HeadRoblox/VolumeBisel,
sem remodelar corpos. Usa os quatro tons de pele do Sábio como referência."""
from pathlib import Path
import math,json,numpy as np,trimesh
from PIL import Image
from trimesh.visual.material import PBRMaterial
from cabelos import head_mesh,bevel_mesh,mesh_for,SAGE,HEAD_WIDTH,CENTER
D=Path(__file__).resolve().parent
OUT=D/'Materiais137'
# Valores médios visíveis, não branco multiplicado por tint.
PALETTE={
 "SkinSage":"cf9d64","SkinBaryon":"c78f5b","SkinGaara":"c29b76","SkinHaku":"c7ac90","SkinTsunade":"c99e74","SkinChakra":"e5b05d",
 "Ink":"201e2a","Charcoal":"292834","Navy":"28374e","Orange":"d46919","Gold":"c9982f","ChakraGold":"e4b647",
 "Brown":"633422","BaryonRed":"b23c28","Carmine":"8b2631","Wine":"722439","WineLight":"8b3448","Rusted":"65303c",
 "Teal":"26716a","TealDark":"254a56","BlueTeal":"2f626c","Steel":"747789","SteelLight":"9297a1","Slate":"58677b",
 "Olive":"78947c","ArmorBone":"afa99d","Mauve":"4c434b","WarmCloth":"b7a48a"
}
OLD={
 'ffbb8b':'SkinSage','f7b58b':'SkinBaryon','f1c6ad':'SkinGaara','e5b797':'SkinGaara','f5c4a8':'SkinGaara','efbe9b':'SkinGaara',
 'ffdbbd':'SkinHaku','f3cdaf':'SkinHaku','ebd5b3':'SkinHaku','ffd3b3':'SkinTsunade','ffdab5':'SkinTsunade','ffd6b1':'SkinTsunade','fff3a0':'SkinChakra',
 '171521':'Ink','242432':'Charcoal','2d364a':'Navy','ef741e':'Orange','ffcf36':'ChakraGold','f4b63c':'Gold','582b20':'Brown',
 'd84b2a':'BaryonRed','b32c27':'Carmine','782136':'Wine','8a2c3b':'Rusted','842b3d':'Wine','9a2f47':'WineLight',
 '187b79':'Teal','117864':'Teal','286d7c':'BlueTeal','155c61':'TealDark','20515e':'TealDark','125b4f':'TealDark',
 '3c3436':'Mauve','9499a9':'Steel','7a7888':'Slate','9195a6':'Steel','989ba9':'Steel','a9b0cb':'SteelLight','68778e':'Slate',
 '3f8056':'Olive','c6b6a4':'ArmorBone','c9d0d9':'SteelLight'
}
def rgb(s):return np.array([int(s[i:i+2],16) for i in (0,2,4)],float)
def face_textures(m,base,skin=False,original_skin=None):
 # Face tiles have their own shallow gradient and fine material detail,
 # mapped across each triangle (rather than a single palette texel).
 N=len(m.faces);grid=math.ceil(math.sqrt(N));tile=20
 atlas=np.zeros((grid*tile,grid*tile,3),np.uint8)
 normals=m.face_normals
 y,x=np.mgrid[0:tile,0:tile]
 rng=np.random.default_rng(172)
 for k,n in enumerate(normals):
  # Discrete painterly levels across the 3D surface, based on the actual
  # vertex palette of Sage for heads; cloth uses directional factors.
  if original_skin is not None: c=original_skin[k]
  else:
   v=.75+.22*max(0,n[2])+.17*max(0,n[1])-.17*max(0,-n[2])-.11*max(0,-n[1])
   if abs(n).max()<.80:v*=.89
   c=base*v
  if skin:
   detail=(.96+.065*x/(tile-1)+.025*y/(tile-1)+rng.normal(0,.008,(tile,tile)))
  else:
   detail=(.91+.12*x/(tile-1)+.05*y/(tile-1)+.018*np.sin(y*2.1+k*.42)+.016*np.cos(x*1.4+k)+rng.normal(0,.012,(tile,tile)))
  atlas[(k//grid)*tile:(k//grid+1)*tile,(k%grid)*tile:(k%grid+1)*tile]=np.clip(c*detail[:,:,None],0,255).astype(np.uint8)
 uv=(np.repeat(np.c_[np.arange(N)%grid,np.arange(N)//grid],3,axis=0)+np.tile(np.array([[.10,.13],[.86,.19],[.45,.87]]),(N,1)))/grid
 uv[:,1]=1-uv[:,1]
 v=m.vertices[m.faces].reshape(-1,3);f=np.arange(len(v)).reshape(-1,3)
 return trimesh.Trimesh(v,f,visual=trimesh.visual.TextureVisuals(uv=uv,material=PBRMaterial(baseColorTexture=Image.fromarray(atlas),metallicFactor=0,roughnessFactor=.86)),vertex_normals=np.repeat(m.face_normals,3,axis=0),process=False)
def paint(kind):
 is_head=kind.startswith('Head')
 k=kind.removeprefix('Head') if is_head else kind.removeprefix('Mat')
 base=rgb(PALETTE[k])
 if is_head:
  # Exact head topology and baked shade distribution of the approved Sage.
  orig=trimesh.load(SAGE,force='scene',process=False).geometry['Head']
  m=orig.copy();m.vertices=(m.vertices-m.bounds.mean(0))/m.extents
  # The four original colors are remapped by median RGB; all normals unchanged.
  original=orig.visual.face_colors[:,:3].astype(float)
  shade=np.clip(original*(base/rgb("cf9d64")),0,255)
  return face_textures(m,base,skin=True,original_skin=shade)
 return face_textures(bevel_mesh(),base,skin=k.startswith("Skin"))
def hair(key):
 m=mesh_for(key)
 # Same topology and silhouette v135, now less bright and closer to Sage.
 from acabamento136 import hair_texture
 c=m.visual.face_colors.copy().astype(float)
 if key=="NarutoBase": c[:,:3]*=np.array([.86,.83,.77])
 elif key=="NarutoKurama1": c[:,:3]*=np.array([.92,.88,.78])
 else: c[:,:3]*=np.array([.89,.83,.78])
 m.visual.face_colors=np.clip(c,0,255).astype(np.uint8)
 return m,hair_texture(m,137+len(key))
def main():
 OUT.mkdir(exist_ok=True);sc=trimesh.Scene()
 entries=[('Mat'+k,paint('Mat'+k)) for k in PALETTE]
 entries += [('Head'+k,paint('Head'+k)) for k in PALETTE if k.startswith("Skin")]
 info={}
 for key in ['NarutoBase','NarutoKurama1','NarutoBaryon']:
  raw,m=hair(key);cen=raw.bounds.mean(0);size=raw.extents;m.vertices-=cen
  info[key]={'center':cen.tolist(),'size':size.tolist()};entries.append((key,m))
 for j,(key,m) in enumerate(entries):
  # No hidden source assets in the place: imported templates stay in storage.
  name='Hair_'+key
  sc.add_geometry(m,geom_name=name,node_name=name,transform=trimesh.transformations.translation_matrix([j%6*1.8,0,j//6*1.8]))
 for name,pos in [('ACW_Origin',[0,0,15]),('ACW_Front',[0,0,17]),('ACW_Up',[0,2,15]),('ACW_Right',[2,0,15])]:
  sc.add_geometry(trimesh.creation.box(extents=[.12,.12,.12]),geom_name=name,node_name=name,transform=trimesh.transformations.translation_matrix(pos))
 sc.export(OUT/'AnimeCarss-Materiais-v137.glb',include_normals=True)
 (OUT/'manifesto.json').write_text(json.dumps({'palette':PALETTE,'map':OLD,'hair':info,'assets':[key for key,_ in entries]},indent=2))
 print(len(entries),'materiais/cabelos, 4 marcadores;',len(sc.geometry),'nós')
if __name__=='__main__':main()
