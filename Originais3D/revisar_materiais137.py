"""Prancha de comparação externa das paletas novas em relação à base."""
import render
from exportar import mat
from materiais137 import PALETTE,OLD,paint,hair
import acabamento136 as finish
from cabelos import CORE,RAW
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from functools import lru_cache
from pathlib import Path
oldMake=render.make;oldHair=render.hair
render.hair=lambda key:finish.sculpt(key) if key in finish.HAIR_KEYS else oldHair(key)
out=Path(__file__).resolve().parent/'Materiais137'
@lru_cache(None)
def material(k):
 m=paint(k);tex=np.array(m.visual.material.baseColorTexture)/255
 uv=m.visual.uv
 x=np.clip((uv[:,0]*(tex.shape[1]-1)).astype(int),0,tex.shape[1]-1)
 y=np.clip(((1-uv[:,1])*(tex.shape[0]-1)).astype(int),0,tex.shape[0]-1)
 return m,tex[y,x,:3]
@lru_cache(None)
def hair137(k):
 raw,mesh=hair(k);return raw
def newMake(name,frame,extras=True):
 d=render.load(name);t,pose,fx,alpha,hidden,*_=d['frames'][frame];world={j[0]:mat(p) for j,p in zip(d['nodes'],pose)}
 tri=[]
 for n,k,sz,c,cf,opacity,*joint in d['parts']:
  if opacity>.95 or (joint and joint[0]=='Hair' and n in RAW):continue
  j=joint[0] if joint else ''
  w=world[j]@mat(cf)
  h=''.join(f'{round(v*255):02x}' for v in c);palette=OLD.get(h)
  if palette and n in CORE and ((j=='Head' and n=='Head') or (k=='Block' and j not in ('Head','Hair','Mask'))):
   key=('Head' if n=='Head' else 'Mat')+palette
   m,col=material(key)
   v=(m.vertices*np.asarray(sz)@w[:3,:3].T+w[:3,3])[m.faces]
   tri.append((v,col[m.faces]));continue
  pts,f=render.shape(k);v=(pts*sz@w[:3,:3].T+w[:3,3])[f]
  col=finish.color(PALETTE[palette])/255*.93 if palette else np.array(c)*(.88 if max(c)>.65 and max(c)-min(c)>.1 else .96)
  tri.append((v,np.broadcast_to(col,v.shape)))
 key=d['key']
 if key.startswith("Naruto"):m=hair137(key)
 else:m=finish.sculpt(key)
 w=world['Hair'];v=(m.vertices@w[:3,:3].T+w[:3,3])[m.faces];col=m.visual.face_colors[:,:3]/255
 tri.append((v,np.broadcast_to(col[:,None,:],v.shape)))
 return tri
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',22)
title=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',27)
b=Image.new('RGBA',(1260,1040),(17,29,44));draw=ImageDraw.Draw(b);draw.text((26,15),"ANIME CARD WARS • PALETAS V137",font=title,fill=(224,242,250))
names=["Naruto • Shippuden","Naruto • Kurama 1","Gaara • Shippuden","Haku • Clássico","Tsunade • Hokage","Naruto • Baryon"]
for i,n in enumerate(names):
 j=i%3;x=12+j*416;y=67+i//3*470
 draw.text((x+12,y),n,font=title,fill=(238,206,125))
 for col,lab in enumerate(["Anterior","V137"]):
  px=x+col*204
  draw.rounded_rectangle((px+3,y+40,px+201,y+370),radius=10,fill=(28,47,69))
  render.make=oldMake if col==0 else newMake
  try:im=render.render(n,198,300,0,10)
  except Exception:raise
  b.alpha_composite(im,(px+3,y+62))
  draw.text((px+43,y+379),lab,font=font,fill=(188,212,226))
draw.text((26,1009),"Geometria original preservada • amostras de textura no render externo",font=font,fill=(165,196,210))
b.convert('RGB').save(out/'Paletas-v137.jpg',quality=94)
