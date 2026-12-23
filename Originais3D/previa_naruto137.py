"""Prancha de poses reais da ação do Naruto; não é captura do Studio."""
from pathlib import Path
import sys,json,numpy as np
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'Testes'))
from bancada import run
import render as rr
from materiais137 import OUT,paint,hair
from cabelos import CORE,RAW
from PIL import Image,ImageDraw,ImageFont,ImageFilter
from functools import lru_cache
script=r'''
local F=require("./Figuras");local S=require("./Encenacao")
local r=F.make(target,"Akari@2:1",1,false);local twins=S.twins(target,"Akari@2:1",1,false)
local m=S.new("NarutoBase","attack",Vector3.zero,V(0,0,5.3),Vector3.zAxis,1,false)
local frames={}
local function actor(a)
 local parts={}
 for _,p in a.model:GetDescendants() do
  if p:IsA("BasePart") and p.Transparency<.95 then
   table.insert(parts,{name=p.Name,j=p:GetAttribute("AnimeJoint"),shape=p.Shape.Name,cf={p.CFrame:GetComponents()},size={p.Size.X,p.Size.Y,p.Size.Z},rgb={p.Color.R,p.Color.G,p.Color.B}})
  end
 end
 return {parts=parts,fade=a.model:GetAttribute("AnimeFade") or 0,hair={a.skeleton.nodes.Hair.world:GetComponents()}}
end
for _,t in {.22,.37,.54,.90,1.10,1.31,1.76,2.035,2.43} do
 local s=S.stage(m,t);F.pose(r,s.base,t,0,0,0,nil,s.act);S.lift(m,s,twins,t)
 local frame={t=t,root={s.base:GetComponents()},actor=actor(r),twins={}}
 for _,c in ipairs(twins) do table.insert(frame.twins,actor(c)) end
 table.insert(frames,frame)
end
print(serde.encode("json",frames))
'''
data=json.loads(run(script))
# sample actual baked material texture at vertices for external preview.
@lru_cache(None)
def mesh(key):
 m=paint(key)
 tex=np.array(m.visual.material.baseColorTexture)/255
 uv=m.visual.uv;x=np.clip((uv[:,0]*(tex.shape[1]-1)).astype(int),0,tex.shape[1]-1);y=np.clip(((1-uv[:,1])*(tex.shape[0]-1)).astype(int),0,tex.shape[0]-1)
 return m,tex[y,x,:3]
raw,_=hair("NarutoBase")
def transform(a,cf):return a@np.array(cf[3:]).reshape(3,3).T+cf[:3]
def geometry(actor,pivot,clone=False):
 tri=[]
 for part in actor['parts']:
  n,j,kind=part['name'],part['j'],part['shape']
  if j=='Hair' and n in RAW:continue
  size=part['size'];c=np.array(part['rgb'])
  if n=='Head' and j=='Head':key='HeadSkinSage'
  elif n in CORE and kind=='Block' and j not in ('Hair','Head','Mask'):
   # Native fallback RGB values were darkened already; fit the baked color.
   from materiais137 import PALETTE,rgb
   key="Mat"+min(PALETTE,key=lambda k:np.linalg.norm(rgb(PALETTE[k])/255*.93-c))
  else:key=None
  if key:
   m,col=mesh(key);v=transform(m.vertices*np.array(size),part['cf'])[m.faces]-pivot
   color=col[m.faces]
  else:
   p,f=rr.shape(kind);v=transform(p*np.array(size),part['cf'])[f]-pivot;color=np.broadcast_to(c,v.shape)
  if clone:color=color*(1-actor['fade']*.50)
  tri.append((v,color))
 v=transform(raw.vertices,actor['hair'])[raw.faces]-pivot
 color=np.broadcast_to((raw.visual.face_colors[:,:3]/255)[:,None,:],v.shape)
 tri.append((v,color))
 return tri
def view(frame,w,h,angle):
 pivot=np.array(frame['root'][:3]);pivot[1]+=.9
 tris=geometry(frame['actor'],pivot)
 if frame['t']<=.60:
  for c in frame['twins']:
   if c['fade']<.85:tris+=geometry(c,pivot,True)
 f=np.concatenate([x for x,c in tris]);color=np.concatenate([c for x,c in tris])
 from scipy.spatial.transform import Rotation
 f=f@Rotation.from_euler('YX',[angle,-9],degrees=True).as_matrix()
 n=np.cross(f[:,1]-f[:,0],f[:,2]-f[:,0]);n/=np.maximum(1e-8,np.linalg.norm(n,axis=1)[:,None])
 sun=np.clip(n@[-.58,.65,.69],0,1)
 shade=np.where(sun>.77,1.12,np.where(sun>.36,1.00,.75))
 col=color*shade[:,None,None]
 lo=f.min(axis=(0,1));hi=f.max(axis=(0,1))
 f-=(lo+hi)*.5
 span=max(3.1,(hi[1]-lo[1])*1.15,(hi[0]-lo[0])*h/w*1.10)
 f*=[2*h/(w*span),2/span,-.10]
 ctx=rr.st.ctx;vbo=ctx.buffer(np.concatenate([f,col],axis=2).astype('f4').tobytes())
 vao=ctx.vertex_array(rr.st.program,[(vbo,'3f 3f','pos','rgb')])
 buf=ctx.simple_framebuffer((w*2,h*2),components=4);buf.use();buf.clear(0,0,0,0);vao.render()
 im=Image.frombytes('RGBA',buf.size,buf.read(components=4)).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
 buf.release();vao.release();vbo.release()
 ink=Image.new('RGBA',im.size,(3,9,18,0));ink.putalpha(im.getchannel('A').filter(ImageFilter.MaxFilter(5)));ink.alpha_composite(im)
 return ink.resize((w,h),Image.Resampling.LANCZOS)
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',20)
title=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',29)
b=Image.new('RGBA',(1080,1190),(17,29,44,255));d=ImageDraw.Draw(b)
d.text((25,20),"NARUTO BASE • V137 • POSES REAIS",font=title,fill=(233,245,253))
labels=['Antecipação','Clones agacham','Impulso','Encolhe as pernas','Giro do corpo','Abre a guarda','Contato · 1,76 s','Pouso em 3 apoios','Retorno aéreo']
for i,frame in enumerate(data):
 x=20+(i%3)*350;y=78+(i//3)*357
 d.rounded_rectangle((x,y,x+333,y+303),radius=14,fill=(26,47,68))
 b.alpha_composite(view(frame,331,299,62 if i in (1,2,3,7) else 24),(x+1,y+2))
 d.text((x+8,y+312),labels[i],font=font,fill=(236,206,127))
 d.text((x+8,y+336),f"{frame['t']:.3f} s",font=font,fill=(188,214,231))
d.text((29,1150),"CFrames amostrados no cliente • render externo sem VFX",font=font,fill=(169,197,215))
b.convert('RGB').save(OUT/'Naruto-poses-v137.jpg',quality=94)
