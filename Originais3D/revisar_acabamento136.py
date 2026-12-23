"""Prancha externa da escultura v136, com as matrizes e poses nativas."""
import render
import acabamento136 as a
from exportar import mat
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from functools import lru_cache
old_make=render.make
old_hair=render.hair
@lru_cache(None)
def new_hair(key):
 return a.sculpt(key) if key in a.HAIR_KEYS else old_hair(key)
render.hair=new_hair
sand_colors={"Unha":"eed1a1","Marca":"383052","Marcas de areia escura":"342a49","Selo da cauda":"403452","Órbita":"251e32","Selo":"392b50","Traço":"483252"}
part_material={"Barriga":"ShuBody","Peito":"ShuBody","Head":"ShuHead","Focinho":"ShuHead","Ombro":"ShuLimb","Punho":"ShuLimb","Garra":"ShuLimb","Anca":"ShuLimb","Cauda":"ShuTail","Pata":"ShuFeet"}
@lru_cache(None)
def sand(key):
 m=a.sand_mesh(key)
 tex=np.asarray(m.visual.material.baseColorTexture)/255
 uv=m.visual.uv.copy();uv[:,0]%=1
 x=np.clip((uv[:,0]*(tex.shape[1]-1)).astype(int),0,tex.shape[1]-1)
 y=np.clip(((1-uv[:,1])*(tex.shape[0]-1)).astype(int),0,tex.shape[0]-1)
 # Offline renderer receives vertex colors sampled from actual atlas.
 vcol=tex[y,x,:3]
 return m,vcol
def make(name,frame,extras=True):
 if name!="Shukaku":return old_make(name,frame,extras)
 d=render.load(name);t,pose,fx,alpha,hidden,*_=d['frames'][frame]
 world={j[0]:mat(p) for j,p in zip(d['nodes'],pose)}
 tri=[]
 for n,k,sz,c,cf,opacity,*joint in d['parts']:
  if opacity>.95:continue
  w=world[joint[0]]@mat(cf)
  if n in part_material:
   m,col=sand(part_material[n])
   v=(m.vertices*np.asarray(sz)@w[:3,:3].T+w[:3,3])[m.faces]
   tri.append((v,col[m.faces]));continue
  pts,f=render.shape(k)
  p=(pts*sz@w[:3,:3].T+w[:3,3])[f]
  c=a.color(sand_colors[n])/255 if n in sand_colors else np.asarray(c)
  tri.append((p,np.broadcast_to(c,p.shape)))
 return tri
render.make=make
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',24)
title=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',29)
b=Image.new('RGBA',(1080,1660),(17,29,44,255))
draw=ImageDraw.Draw(b);draw.text((34,21),"ACABAMENTO V136 • ESTUDO 3D",(227,242,250),font=title)
for i,name in enumerate(["Gaara • Shippuden","Haku • Clássico","Tsunade • Senju","Shukaku"]):
 y=83+i*385
 draw.text((30,y),name,(240,200,109),font=title)
 for j,(angle,label) in enumerate([(0,"Frente"),(90,"Perfil"),(180,"Costas")]):
  x=24+j*350
  draw.rounded_rectangle((x,y+42,x+332,y+348),radius=14,fill=(26,46,67,255))
  im=render.render(name,330,300,0,angle)
  b.alpha_composite(im,(x+1,y+45))
  draw.text((x+92,y+352),label,(199,220,232),font=font)
draw.text((30,1622),"Malhas e materiais reais • montagem externa, não captura do Roblox Studio",font=font,fill=(165,196,210))
b.convert('RGB').save(a.OUT/'Comparacao-136.jpg',quality=94)
