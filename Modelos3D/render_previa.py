"""Prévia offline das malhas GLB reais em composição; não é renderização do Roblox."""
from pathlib import Path
import math,re,trimesh,numpy as np
from PIL import Image,ImageDraw,ImageFont
root=Path(__file__).resolve().parent
names=['Dunas','Pradaria','Inferno','Noite Escura','Bosque','Geleira','Céu','Rochoso']
colors=[(205,160,87),(113,164,78),(80,62,79),(65,83,116),(75,129,95),(151,197,219),(122,173,218),(120,127,144)]
layout=[]
for l in (root.parent/'Fonte/CatalogoBiomas.luau').read_text().splitlines():
 if l.startswith(' {{'):layout.append([(n,*map(float,[x,z,s,a])) for n,x,z,s,a in re.findall(r'\{"(\w+)",([-\d.]+),([-\d.]+),([-\d.]+),([-\d.]+)\}',l)])
cache={n:trimesh.load(root/f'{n}.glb',force='scene').to_mesh() for world in layout for n,*_ in world}
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',24)
small=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',16)
back=np.array([.24,.74,.63]);back/=np.linalg.norm(back);right=np.cross([0,1,0],back);right/=np.linalg.norm(right);up=np.cross(back,right);basis=np.array([right,up,back]).T
light=np.array([-.5,.8,.5]);light/=np.linalg.norm(light)
def primitive(size,pos,color,kind='box'):
 if kind=='box':m=trimesh.creation.box(extents=size)
 elif kind=='ball':m=trimesh.creation.uv_sphere(count=[16,12]);m.apply_scale(np.array(size)/2)
 else:m=trimesh.creation.cylinder(radius=size[0]/2,height=size[1],sections=32);m.apply_transform(trimesh.transformations.euler_matrix(-math.pi/2,0,0))
 m.apply_translation(pos);m.visual.face_colors=[*color,255];return m
W,H=620,430;atlas=Image.new('RGB',(W*2,H*4+80),(22,29,37));draw=ImageDraw.Draw(atlas)
draw.text((24,14),'ANIME CARSS  /  V0.9  /  MODELOS 3D',font=font,fill=(244,237,217));draw.text((24,47),'Prévia offline das malhas exportadas • escala e composição do catálogo • não é captura do Roblox',font=small,fill=(180,196,203))
for i,world in enumerate(layout):
 im=Image.new('RGB',(W,H),(32,43,49));d=ImageDraw.Draw(im)
 scene=[primitive((11.8,.9,10.5),(0,-.55,5.15),(113,75,49)),primitive((11.3,.13,10.15),(0,.18,5.15),colors[i])]
 for x in [-2.1,2.1]:
  for z in [1.75,4.95,8.15]:scene.append(primitive((.75,.035),(x,.34,z),tuple(int(a*.82) for a in colors[i]),'disk'))
 for x,z in [(-4.6,3.4),(4.6,7.1)]:scene.append(primitive((1.82,.24,2.8),(x,.19,z),tuple(min(255,int(c*1.13)) for c in colors[i]),'ball'))
 for name,x,z,s,a in world:
  m=cache[name].copy();m.apply_scale(s);m.apply_transform(trimesh.transformations.euler_matrix(0,math.radians(a),0));m.apply_translation([x,.25,z]);scene.append(m)
 tri=[];cols=[];dep=[];layers=[]
 for k,m in enumerate(scene):
  t=m.triangles;pr=t@basis;normal=m.face_normals;keep=(normal@back)>0
  pr=pr[keep];normal=normal[keep];fc=m.visual.face_colors[keep,:3].astype(float)
  shade=.64+.36*np.maximum(0,normal@light)
  tri.extend(pr[:,:,:2]);cols.extend(np.clip(fc*shade[:,None],0,255).astype(int));dep.extend(pr[:,:,2].mean(1));layers.extend([0 if k<2 else 1 if k<8 else 2]*len(pr))
 t=np.array(tri);low=t.reshape(-1,2).min(0);hi=t.reshape(-1,2).max(0);scale=min((W-36)/(hi[0]-low[0]),(H-82)/(hi[1]-low[1]));center=(low+hi)/2
 for j in np.lexsort((dep,layers)):
  p=(t[j]-center)*scale;p[:,0]+=W/2;p[:,1]=-p[:,1]+(H+30)/2
  d.polygon([tuple(v) for v in p],fill=tuple(cols[j]))
 d.text((20,12),names[i],font=font,fill=(245,240,221));d.text((20,40),'6 posições · '+str(len(world))+' grupos decorativos',font=small,fill=(186,203,208))
 atlas.paste(im,((i%2)*W,80+(i//2)*H))
atlas.save(root.parent/'Previa_Modelos_v09.png');print(atlas.size)
