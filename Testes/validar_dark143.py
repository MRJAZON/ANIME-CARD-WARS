"""Valida a família escura v143 na bancada Lune, usando as rotas reais."""
from bancada import run
import json,math
from pathlib import Path
code=r'''
local S=require("./Encenacao")
local E=require("./Efeitos3D")
local keys={Hashirama="Hashirama@4:1",MadaraUchiha="Madara@3:1",Orochimaru="Orochimaru@3:1"}
local list={}
local function gather(model)
 local rows={}
 for _,p in model:GetDescendants() do
  if p:IsA("BasePart") and p.Transparency<.95 then
   table.insert(rows,{name=p.Name,joint=p:GetAttribute("AnimeJoint"),shape=if p:IsA("Part") then p.Shape.Name else "Block",cf={p.CFrame:GetComponents()},size={p.Size.X,p.Size.Y,p.Size.Z},rgb={p.Color.R,p.Color.G,p.Color.B},alpha=p.Transparency})
  end
 end
 return rows
end
local function finite(model)
 for _,p in model:GetDescendants() do
  if p:IsA("BasePart") then
   for _,v in {p.CFrame:GetComponents()} do assert(v==v and math.abs(v)<1000,p.Name) end
  end
 end
end
local function near(a,b)
 assert((a.Position-b.Position).Magnitude<.002)
 assert((a.LookVector-b.LookVector).Magnitude<.002)
 assert((a.UpVector-b.UpVector).Magnitude<.002)
end
for k,id in keys do
 local r=F.make(target,id,1,false);assert(not r.missing,k)
 F.pose(r,home,0,0,0,0)
 local rig=assert(r.skeleton);assert(#rig.order>=20,k)
 F.pose(r,home,0,0,0,0)
 local fx=E.new(target,242)
 local m=S.new(k,"attack",Vector3.zero,V(0,0,5.3),Vector3.zAxis,1,false)
 local maxFX=0;local minHip=100;local maxHip=-100
 for _,limit in {242,136} do
  local pool=E.new(target,limit)
  for sample=0,90 do
   local t=sample/90*m.plan.duration
   local s=S.stage(m,t)
   F.pose(r,s.base,0,0,0,0,nil,s.act)
   E.begin(pool);E.draw(pool,m,s,r,t,{V(0,1.38,5.3)});E.finish(pool)
   assert(s.base.Position.Magnitude<.001,k)
   assert(pool.n+pool.meshN<=limit,k);maxFX=math.max(maxFX,pool.n+pool.meshN)
   finite(r.model)
   local y=rig.nodes.Root.world.Position.Y;minHip=math.min(minHip,y);maxHip=math.max(maxHip,y)
  end
  E.clear(pool)
 end
 assert(maxFX>=10 and maxHip-minHip>.10,k)
 local frames={}
 for _,t in {0,m.plan.contact*.28,m.plan.contact*.63,m.plan.contact,m.plan.release+.12,m.plan.duration} do
  local s=S.stage(m,t)
  F.pose(r,s.base,0,0,0,0,nil,s.act)
  E.begin(fx);E.draw(fx,m,s,r,t,{V(0,1.38,5.3)});E.finish(fx)
  local geom=gather(r.model);local effects={}
  for i=1,fx.n do local p=fx.parts[i]
   table.insert(effects,{name=p.Name,shape=p.Shape.Name,cf={p.CFrame:GetComponents()},size={p.Size.X,p.Size.Y,p.Size.Z},rgb={p.Color.R,p.Color.G,p.Color.B},alpha=p.Transparency})
  end
  table.insert(frames,{body=geom,fx=effects,hairCF={rig.nodes.Hair.world:GetComponents()}})
 end
 local s=S.stage(m,m.plan.contact)
 F.pose(r,s.base,0,0,0,0,nil,s.act)
 local hand=rig.nodes.RightHand.world;local body=rig.nodes.Root.world
 s=S.stage(m,m.plan.release-.001)
 F.pose(r,s.base,0,0,0,0,nil,s.act)
 near(hand,rig.nodes.RightHand.world);near(body,rig.nodes.Root.world)
 E.clear(fx)
 table.insert(list,{key=k,frames=frames,maxFX=maxFX,hipMotion=maxHip-minHip})
end
local wall=E.new(target,136)
E.begin(wall);E.guard(wall,V(0,1.38,0),Vector3.zAxis,.14,"Hashirama");E.finish(wall)
assert(wall.n>=14 and wall.n<=136)
E.begin(wall);E.guard(wall,V(0,1.38,0),Vector3.zAxis,.60,"Hashirama");E.finish(wall)
assert(wall.n==0);E.clear(wall)
print(serde.encode("json",list))
'''
if __name__=='__main__':
 rows=json.loads(run(code))
 print("Dark143: 546 quadros com pose/FX, contato, retorno, limite de peças, movimento do quadril e defesa de Hashirama.")
 for row in rows:
  print(row['key'],len(row['frames'][0]['body']),"peças,",row['maxFX'],"FX simultâneos, qΔ",round(row['hipMotion'],3))
 if '--preview' in __import__('sys').argv:
  (Path(__file__).parent.parent/'Originais3D'/'Previas143').mkdir(parents=True,exist_ok=True)
  (Path(__file__).parent.parent/'Originais3D'/'Previas143'/'dark-amostras.json').write_text(json.dumps(rows))
