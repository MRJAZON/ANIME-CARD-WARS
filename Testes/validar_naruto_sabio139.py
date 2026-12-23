"""Animação Sábio: bancada Lune com as caixas reais das 12 malhas (não Studio)."""
import json,math
import numpy as np
from offline import run_luau
from fixture_r6 import prefix,script
src=script+r'''
local Camera=require("./CameraAtaque")
local Cine=require("./Cinematica")
local V=Vector3.new
local r=N.make(test,model,"Sábio",1)
assert(r.rigid and not r.articulated and r.available)
local frames={}
local function floor(p)
 local c=p.CFrame;local h=p.Size*.5
 return c.Position.Y-math.abs(c.RightVector.Y)*h.X-math.abs(c.UpVector.Y)*h.Y-math.abs(c.LookVector.Y)*h.Z
end
for _,target in {V(-2.8,0,5.3),V(0,0,5.3),V(2.8,0,5.3),V(10,0,36),V(-10,0,36),V(0,0,42)} do
 local x=target.X
 local source=V(0,0,0);local dest=target
 local a=math.atan2(x,target.Z)
 local orient=CFrame.Angles(0,a,0)
 N.pose(r,orient,0,nil,0)
 local rest={}
 for _,p in parts do rest[p.nome]=r.model[p.nome].CFrame end
 local function poseAt(age,clock)
  local position=Camera.travel(source,dest,age)
  local base=CFrame.new(position)*orient
  N.pose(r,base,clock,age,0)
  assert((r.root.CFrame.Position-base.Position).Magnitude<.0001)
  local hand=N.hand(r);local delta=r.model.RightArm.CFrame:PointToObjectSpace(hand)
  assert(math.abs(delta.Y+r.model.RightArm.Size.Y*.5)<.003 and math.abs(delta.X)<.003 and math.abs(delta.Z)<.003,"hand "..tostring(age).." "..tostring(delta))
  assert(math.min(floor(r.model.LeftLeg),floor(r.model.RightLeg))>=-.001,"floor "..tostring(age))
  return hand,r.model.Torso.CFrame,r.model.RightLeg.CFrame
 end
 for i=0,270 do
  local age=i/60
  local hand,torso,leg=poseAt(age,age)
  local f={offset=x,t=age,hand={hand.X,hand.Y,hand.Z},base={r.base.Position.X,r.base.Position.Y,r.base.Position.Z},parts={}}
  for _,p in parts do
   local part=r.model[p.nome]
   local cf={part.CFrame:GetComponents()}
   for _,v in cf do assert(v==v and math.abs(v)<10000) end
   f.parts[p.nome]={cf=cf,size={part.Size.X,part.Size.Y,part.Size.Z}}
  end
  if i%2==0 then table.insert(frames,f) end
 end
 local function sample(fps)
  for i=0,math.floor(2.92*fps) do poseAt(i/fps,10) end
  return poseAt(2.92,10)
 end
 local h30,b30,l30=sample(30);local h60,b60,l60=sample(60)
 assert((h30-h60).Magnitude<.0001 and (b30.Position-b60.Position).Magnitude<.0001 and (l30.Position-l60.Position).Magnitude<.0001)
 assert((Camera.travel(source,dest,Cine.impact)-dest).Magnitude>1)
 assert(Camera.travel(source,dest,Cine.impact)==Camera.travel(source,dest,3.31))
 assert(Camera.travel(source,dest,Cine.duration)==source)
 local contactHand=poseAt(Cine.impact,0)
 assert((contactHand-(dest+V(0,1.38,0))).Magnitude<.36,"Rasengan fora do alvo")
 poseAt(Cine.duration,0)
 for n,cf in rest do assert((r.model[n].CFrame.Position-cf.Position).Magnitude<.0001) end
end
print(serde.encode("json",frames))
'''
try: data=json.loads(run_luau(src,'lune',prefix,lambda n,s:s.replace('chest.Position-scroll.Position','chest.CFrame.Position-scroll.CFrame.Position'),capture=True))
except Exception as e: print(getattr(e,'stderr',e));raise
def tr(p):
 return np.array(p['cf'][:3]),np.array(p['cf'][3:]).reshape(3,3),np.array(p['size'])*.5*.94
def penetration(a,b):
 ca,A,ea=tr(a);cb,B,eb=tr(b);d=cb-ca
 axes=[*A.T,*B.T]+[np.cross(u,v) for u in A.T for v in B.T]
 overlaps=[]
 for axis in axes:
  n=np.linalg.norm(axis)
  if n<1e-6:continue
  axis=axis/n
  overlaps.append(abs(axis@A)@ea+abs(axis@B)@eb-abs(axis@d))
 return max(0,min(overlaps))
hits=[]
for f in data:
 p=f['parts']
 for a,b in [('RightArm','Torso'),('LeftArm','Torso'),('RightArm','LeftArm'),('RightArm','Head'),('LeftArm','Head')]:
  d=penetration(p[a],p[b])
  if d>.018:hits.append((f['offset'],round(f['t'],3),a,b,round(d,4)))
from pathlib import Path
Path("/tmp/sage139-poses.json").write_text(json.dumps(data))
print(len(data),'quadros; mão no Rasengan correta; piso, retorno, contato, 30/60 FPS determinísticos.')
print('Interseções de caixas:',len(hits),hits[:12],hits[-8:])
for i in range(0,len(data),136):
 f=data[i:i+136]
 first=f[0]['parts']['RightLeg']['cf']
 final=max(math.degrees(math.acos(np.clip((np.trace(np.array(first[3:]).reshape(3,3).T@np.array(x['parts']['RightLeg']['cf'][3:]).reshape(3,3))-1)/2,-1,1))) for x in f)
 assert final>35
print('Movimento real das pernas superior a 35 graus.')
assert not hits,hits[:10]
