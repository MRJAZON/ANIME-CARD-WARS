"""Render externo de poses reais: testa o aspecto de uma escultura sem Studio."""
import json,sys
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw,ImageFont
D=Path(__file__).resolve().parent
sys.path.insert(0,str(D.parent/'Testes'))
from bancada import run
import render as renderer
from hair_rock143 import build
hair=build()
data=json.loads(run(r'''
local S=require("./Encenacao")
local FX=require("./Efeitos3D")
local ids={JirayaClassico={"Jiraya@5:1",.60,1.98},SasukeShippuden={"Sasuke@8:1",.71,1.45},Tobi={"Tobi@8:1",1.38,1.91}}
local frames={}
for _,key in {"JirayaClassico","SasukeShippuden","Tobi"} do
 local id=ids[key][1]
 local r=F.make(target,id,1,false);F.pose(r,home,0,0,0,0)
 local pool=FX.new(target,242)
 local m=S.new(key,"attack",V(0,0,0),V(0,0,5.3),Vector3.zAxis,1,false)
 local samples={}
 for i,age in {0,ids[key][2],ids[key][3],m.plan.release+.2} do
  local alpha=0
  if i==1 then F.pose(r,home,0,0,0,0) else
   local s=S.stage(m,age);alpha=s.alpha
   F.pose(r,s.base,age,0,0,0,nil,s.act)
   FX.begin(pool);FX.draw(pool,m,s,r,age,{});FX.finish(pool)
  end
  local parts={}
  local function write(part,opacity)
   table.insert(parts,{part.Name,part.Shape.Name,{part.Size.X,part.Size.Y,part.Size.Z},{part.Color.R,part.Color.G,part.Color.B},{part.CFrame:GetComponents()},opacity,part:GetAttribute("AnimeJoint") or ""})
  end
  for _,p in r.model:GetDescendants() do if p:IsA("BasePart") then write(p,math.max(alpha,p.Transparency)) end end
  if i>1 then for j=1,pool.n do local p=pool.parts[j];write(p,p.Transparency) end end
  table.insert(samples,{parts=parts,hair={r.skeleton.nodes.Hair.world:GetComponents()},alpha=alpha})
 end
 frames[key]=samples
end
print(serde.encode("json",frames))
'''))
def make(name,frame,extras=True):
 tri=[]
 sample=data[name][frame]
 for n,k,sz,c,cf,alpha,joint in sample["parts"]:
  if joint=="Hair":continue
  if alpha>=.70 or n.endswith('halo'):continue
  matrix=np.eye(4);matrix[:3,:3]=np.reshape(cf[3:],(3,3));matrix[:3,3]=cf[:3]
  pts,f=renderer.shape(k)
  pos=(pts*sz@matrix[:3,:3].T+matrix[:3,3])[f]
  color=np.array(c)*(1-alpha*.45)+np.array([.09,.22,.34])*alpha*.45
  tri.append((pos,np.broadcast_to(color,pos.shape)))
 if sample["alpha"]<.7:
  m=hair[name];cf=sample["hair"]
  mat=np.reshape(cf[3:],(3,3));pos=(m.vertices@mat.T+cf[:3])[m.faces]
  col=m.visual.face_colors[:,:3]/255
  tri.append((pos,np.broadcast_to(col[:,None,:],pos.shape)))
 return tri
renderer.make=make
b=Image.new('RGBA',(1440,1190),(18,30,47));draw=ImageDraw.Draw(b)
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',21)
title=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',30)
draw.text((25,16),'ANIME CARD WARS • V143 • JIRAYA / SASUKE / TOBI',font=title,fill='#f9eed6')
for i,key in enumerate(('JirayaClassico','SasukeShippuden','Tobi')):
 y=68+i*370
 draw.text((24,y),key,font=title,fill='#fac978')
 for j in range(4):
  x=20+j*355
  draw.rounded_rectangle((x,y+43,x+340,y+328),radius=12,fill='#213a54')
  im=renderer.render(key,330,282,j,(-15,23,-32,37)[j],'action')
  b.alpha_composite(im,(x+5,y+44))
  draw.text((x+5,y+333),('GUARDA','AÇÃO','CONTATO','CONTINUIDADE')[j],font=font,fill='#bcd4e5')
f=D/'Previas'/'Rock-v143.jpg';b.convert('RGB').save(f,quality=93)
print(f)
