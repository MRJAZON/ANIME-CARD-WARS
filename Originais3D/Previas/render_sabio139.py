"""Execute Testes/validar_naruto_sabio139.py primeiro para amostrar o rig com Lune. Renderização offline da geometria aprovada; não é captura do Roblox Studio."""
import json,math,base64,struct,re
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw,ImageFont
root=Path(__file__).resolve().parents[2]
data=json.load(open('/tmp/sage139-poses.json'))
text=(root/'Fonte/SageDados.luau').read_text()
palette=re.search(r'cores="([^"]+)"',text).group(1)
colors=np.array([[int(palette[i+j:i+j+2],16) for j in (0,2,4)] for i in range(0,len(palette),6)])
meshes={}
for name,n,raw in re.findall(r'nome="([^"]+)",junta="[^"]+",centro=\{[^}]+\},n=(\d+),dados="([^"]+)"',text):
 n=int(n);raw=base64.b64decode(raw)
 vertices=np.frombuffer(raw[:6*n],'<i2').reshape(-1,3)/8192
 faces=np.array([struct.unpack_from('<HHHB',raw,i) for i in range(n*6,len(raw),7)])
 meshes[name]=(vertices,faces)
dims=json.load(open(root/'ModelosTropa/Sage_Juntas.json'))
samples=[(0,'GUARDA'),(.90,'ABERTURA'),(1.47,'FORMAÇÃO'),(2.65,'ANTECIPAÇÃO'),(2.90,'ARRANCADA'),(3.20,'CONTATO'),(3.45,'CONTINUIDADE'),(3.97,'RETORNO')]
W,H=360,340
board=Image.new('RGB',(W*4,H*2),(25,28,39));font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',18)
cam=np.array([.65,.25,1.]);cam/=np.linalg.norm(cam)
right=np.cross([0,1,0],cam);right/=np.linalg.norm(right)
up=np.cross(cam,right)
sun=np.array([-.35,.8,.5]);sun/=np.linalg.norm(sun)
for k,(t,label) in enumerate(samples):
 f=min(data[136:272],key=lambda p:abs(p['t']-t))
 img=Image.new('RGB',(W,H),(31,38,50));dr=ImageDraw.Draw(img)
 dr.ellipse((78,289,282,309),fill=(20,24,31))
 tris=[]
 for name,(v,faces) in meshes.items():
  o=f['parts'][name]
  scale=np.mean(np.array(o['size'])/np.array(dims[name]['dimensoes']))
  c=np.array(o['cf'][:3])-np.array(f['base'])
  R=np.array(o['cf'][3:]).reshape(3,3)
  XYZ=v*scale@R.T+c
  for a,b,d,color in faces:
   pts=XYZ[[a,b,d]]
   normal=np.cross(pts[1]-pts[0],pts[2]-pts[0])
   norm=np.linalg.norm(normal)
   if norm<1e-8:continue
   normal/=norm
   shade=.64+.36*max(0,float(normal@sun))
   rgb=tuple(np.clip(colors[color]*shade,0,255).astype(int).tolist())
   xx=pts@right*92+W/2
   yy=292-pts@up*92
   tris.append((float(pts.mean(axis=0)@cam),list(zip(xx,yy)),rgb))
 for _,poly,col in sorted(tris,key=lambda x:x[0]):dr.polygon(poly,fill=col)
 dr.text((12,12),label+f'  {t:.2f}s',font=font,fill=(230,232,241))
 board.paste(img,(k%4*W,k//4*H))
board.save(root/'Originais3D/Previas/Naruto-Sabio-v139-storyboard.png')
