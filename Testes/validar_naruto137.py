"""Naruto Base v137: poses reais do cliente em Lune, não Roblox Studio."""
import json,math
import numpy as np
from bancada import run
src=r'''
local S=require("./Encenacao")
local B=require("./RigTropa")
local F=require("./Figuras")
local r=F.make(target,"Akari@2:1",1,false)
F.pose(r,home,0,0,0,0)
local b=assert(r.skeleton)
local copies=S.twins(target,"Akari@2:1",1,false)
local frames={}
local function near(a,b,eps)
 assert((a.Position-b.Position).Magnitude<eps)
 assert((a.LookVector-b.LookVector).Magnitude<eps)
end
local function snapshot(label,t,s)
 local parts={}
 for _,p in r.model:GetDescendants() do if p:IsA("BasePart") and p.Transparency<.95 then table.insert(parts,{n=p.Name,j=p:GetAttribute("AnimeJoint"),cf={p.CFrame:GetComponents()},size={p.Size.X,p.Size.Y,p.Size.Z}}) end end
 table.insert(frames,{label=label,t=t,parts=parts,base={s.base:GetComponents()}})
end
for _,targetX in {-2.8,0,2.8} do
 local m=S.new("NarutoBase","attack",Vector3.zero,V(targetX,0,5.3),Vector3.zAxis,1,false)
 assert(m.plan.duration==2.65 and m.plan.contact==1.76 and #m.plan.pulses==1)
 assert(S.stage(m,1.759).phase=="ATTACK" and S.stage(m,1.76).phase=="IMPACT")
 local function apply(t,clock)
  local s=S.stage(m,t);F.pose(r,s.base,clock,0,0,0,nil,s.act)
  S.lift(m,s,copies,clock)
  return s
 end
 apply(0,0);local footR=b.nodes.RightFoot.items[1].part.CFrame;local footL=b.nodes.LeftFoot.items[1].part.CFrame
 for i=0,159 do
  local t=i/60;local s=apply(t,t)
  if t<.54 then
   near(b.nodes.RightFoot.items[1].part.CFrame,footR,.0003)
   near(b.nodes.LeftFoot.items[1].part.CFrame,footL,.0003)
  end
  snapshot("attack"..targetX,t,s)
 end
 local s=apply(2.65,0);assert(s.phase=="IDLE" and s.base.Position.Magnitude<.0001)
 local function pose(t)
  apply(t,12)
  return b.nodes.RightHand.world,b.nodes.Root.world
 end
 local a1,p1=pose(1.76);local a2,p2=pose(1.845)
 near(a1,a2,.003);near(p1,p2,.003)
 local function sample(fps)
  for i=0,math.floor(1.1*fps) do pose(i/fps) end
  return pose(1.1)
 end
 local a30,p30=sample(30);local a60,p60=sample(60)
 near(a30,a60,.0002);near(p30,p60,.0002)
end
-- The two clones are independent and never slide during the lifting pose.
local m=S.new("NarutoBase","attack",Vector3.zero,V(0,0,5.3),Vector3.zAxis,1,false)
local first=S.stage(m,.18);S.lift(m,first,copies,.18)
local left=copies[1].skeleton.nodes.RightFoot.items[1].part.CFrame
local right=copies[2].skeleton.nodes.RightFoot.items[1].part.CFrame
for i=11,36 do
 local t=i/60;local s=S.stage(m,t);S.lift(m,s,copies,t)
 near(copies[1].skeleton.nodes.RightFoot.items[1].part.CFrame,left,.002)
 near(copies[2].skeleton.nodes.RightFoot.items[1].part.CFrame,right,.002)
end
assert(copies[1].model~=copies[2].model and copies[1].model~=r.model)
local short=S.new("NarutoBase","attack",Vector3.zero,V(0,0,5.3),Vector3.zAxis,1,true)
assert(short.plan.contact==.23 and short.plan.duration==.65)
local _,rot=b.nodes.RightUpperLeg.world:ToAxisAngle()
print(serde.encode("json",frames))
'''
frames=json.loads(run(src))
def tr(p):
    c=np.array(p['cf'][:3]);R=np.array(p['cf'][3:]).reshape(3,3);e=np.array(p['size'])*.5
    return c,R,e
def lower(p):c,R,e=tr(p);return c[1]-(np.abs(R)@e)[1]
def sat(a,b):
    ca,A,ea=tr(a);cb,B,eb=tr(b);ea*=.95;eb*=.95
    R=A.T@B;t=A.T@(cb-ca);ar=np.abs(R)+1e-8
    overlap=min(np.min((ea+ar@eb)-abs(t)),np.min((eb+ar.T@ea)-abs(R.T@t)))
    for i in range(3):
        for j in range(3):
            d=abs(t[(i+2)%3]*R[(i+1)%3,j]-t[(i+1)%3]*R[(i+2)%3,j])
            ra=ea[(i+1)%3]*ar[(i+2)%3,j]+ea[(i+2)%3]*ar[(i+1)%3,j]
            rb=eb[(j+1)%3]*ar[i,(j+2)%3]+eb[(j+2)%3]*ar[i,(j+1)%3]
            if ra+rb-d< -1e-6:return False
    return overlap>1e-6
def piece(p,j,n):return next(x for x in p if x.get('j')==j and x['n']==n)
minimum=5;landing={};collision={}
for f in frames:
    p=f['parts'];t=f['t'];label=f['label']
    torso=max([v for v in p if v.get('j')=='UpperTorso' and v['n']=='Colete'],key=lambda x:np.prod(x['size']))
    minimum=min(minimum,min(lower(v) for v in p if 'Foot' in (v.get('j') or '')))
    for side in ('Right','Left'):
        for j,n in [(side+'LowerArm','Antebraço'),(side+'Hand','Mão')]:
            if sat(piece(p,j,n),torso):collision.setdefault(label,[]).append((round(t,3),j))
    if 1.98<=t<=2.10:
        landing[label]=min(landing.get(label,5),lower(piece(p,'LeftHand','Mão')))
    for v in p:
        assert np.isfinite(v['cf']).all()
        _,R,_=tr(v);assert np.max(abs(R.T@R-np.eye(3)))<.00015
print(len(frames),"amostras; menor altura de pé",round(minimum,4),"studs; apoio da mão no pouso (studs):",landing)
print("Interseções caixas de mão/antebraço e tronco:",collision)
assert minimum>-.002 and all(-.08<x<.15 for x in landing.values()),(minimum,landing)
assert not collision
