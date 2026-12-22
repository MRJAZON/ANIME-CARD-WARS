"""Sábio do proprietário. Preserva as superfícies, cria UV por face e dados de malha local."""
import base64,hashlib,json,math,struct
from pathlib import Path
import numpy as np
from PIL import Image
import trimesh
from trimesh.visual.material import PBRMaterial
d=Path(__file__).resolve().parent
src=d/'Naruto_Sage_R6.glb'
assert hashlib.sha256(src.read_bytes()).hexdigest()=='f2e5ad786592952e25c9f126b3155341996e98fcc6122df3879b627d9f8a7b4e'
scene=trimesh.load(src,force='scene',process=False)
joints={'RightLeg':'RightLeg','LeftLeg':'LeftLeg','Torso':'Torso','RightArm':'RightUpperArm','LeftArm':'LeftUpperArm',
        'Cloak':'Cape','CloakBack':'Cape','Collar':'Torso','Scroll':'Torso','Head':'Head','Headband':'Head','Hair':'Head'}
assert set(joints)==set(scene.geometry)
palette=np.unique(np.vstack([p.visual.vertex_colors[:,:3] for p in scene.geometry.values()]),axis=0)
assert len(palette)<256
lookup={tuple(c):n for n,c in enumerate(palette)}
atlas=np.zeros((16,16,3),np.uint8)
atlas.reshape(-1,3)[:len(palette)]=palette
image=Image.fromarray(atlas).resize((512,512),Image.Resampling.NEAREST)
image.save(d/'Sage_Paleta.png')
material=PBRMaterial(name='Sage_Cor',baseColorTexture=image,metallicFactor=0,roughnessFactor=.9,doubleSided=True)
out=trimesh.Scene()
luau=['--!strict','-- Malhas derivadas exclusivamente do GLB fornecido. ModelosTropa/preparar.py',
      'return {cores="'+palette.tobytes().hex()+'",partes={']
report={}
for name,p in scene.geometry.items():
 assert np.isfinite(p.vertices).all() and np.isfinite(p.face_normals).all() and p.is_winding_consistent and p.volume>0
 assert np.all(p.area_faces>1e-11)
 colors=p.visual.vertex_colors[:,:3]
 assert (colors[p.faces]==colors[p.faces][:,:1]).all()
 idx=np.array([lookup[tuple(c)] for c in colors])
 center=p.bounds.mean(0)
 vertices,remap=np.unique(p.vertices,axis=0,return_inverse=True)
 faces=remap.flatten()[p.faces]
 coded=np.rint((vertices-center)*8192)
 assert np.abs(coded).max()<32767
 packed=coded.astype('<i2').tobytes()+b''.join(struct.pack('<HHHB',*f,int(c)) for f,c in zip(faces,idx[p.faces[:,0]]))
 q=coded/8192
 assert np.max(np.abs(q+center-vertices))<=1/16384
 t=q[faces];norm=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0])
 assert np.all((norm*p.face_normals).sum(axis=1)>0)
 luau.append(' {nome="%s",junta="%s",centro={%s},n=%d,dados="%s"},'%(name,joints[name],','.join(map(str,center)),len(vertices),base64.b64encode(packed).decode()))
 report[name]=dict(centro=center.tolist(),dimensoes=p.extents.tolist(),vertices=len(vertices),triangulos=len(p.faces),articulacao=joints[name])
 uv=np.stack([(idx%16+.5)/16,1-(idx//16+.5)/16],axis=1)
 new=trimesh.Trimesh(vertices=p.vertices-center,faces=p.faces,vertex_normals=np.repeat(p.face_normals,3,axis=0),
      visual=trimesh.visual.TextureVisuals(uv=uv,material=material),process=False)
 out.add_geometry(new,geom_name=name,node_name=name,transform=trimesh.transformations.translation_matrix(center))
luau+=['}}','']
target=d.parent/'Fonte'/'SageDados.luau'
target.write_text('\n'.join(luau))
assert target.stat().st_size<190000
(d/'Sage_Juntas.json').write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n')
glb=d/'Naruto_Sage_R6_Studio.glb'
out.export(glb,include_normals=True)
second=trimesh.load(glb,force='scene',process=False)
assert len(second.geometry)==12 and np.allclose(scene.bounds,second.bounds,atol=1e-5)
for name,p in second.geometry.items():
 old=scene.geometry[name]
 assert np.allclose(p.vertices+second.graph[name][0][:3,3],old.vertices,atol=1e-5)
 assert np.array_equal(old.faces,p.faces)
 u,v=p.visual.uv.T
 assert np.array_equal(atlas[((1-v)*16).astype(int),(u*16).astype(int)],old.visual.vertex_colors[:,:3])
print('12 malhas,',len(palette),'cores,',sum(len(p.faces) for p in second.geometry.values()),'triângulos. Posições, índices, UV, cores e normais conferidos.')
