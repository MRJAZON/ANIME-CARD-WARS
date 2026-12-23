"""Amostra as 12 esculturas e coreografias canônicas usando Lune; não substitui Play no Studio."""
import json, math
from pathlib import Path
from bancada import run
from offline import ROOT
code=r'''
local S=require("./Encenacao")
local Motion=require("./Movimentos")
local FX=require("./Efeitos3D")
local O=require("./Originais")
local forms=require("./Elenco")
local output={}
local V=Vector3.new
local function read(model)
 local parts={}
 for _,p in ipairs(model:GetDescendants()) do
  if p:IsA("BasePart") and p.Transparency<.95 then
   table.insert(parts,{name=p.Name,joint=p:GetAttribute("AnimeJoint"),shape=if p:IsA("Part") then p.Shape.Name else "Block",cf={p.CFrame:GetComponents()},size={p.Size.X,p.Size.Y,p.Size.Z},rgb={p.Color.R,p.Color.G,p.Color.B},alpha=p.Transparency})
  end
 end
 return parts
end
local function finite(model)
 for _,p in ipairs(model:GetDescendants()) do
  if p:IsA("BasePart") then
   for _,x in {p.CFrame:GetComponents()} do assert(x==x and math.abs(x)<1e4,p.Name) end
   for _,x in {p.Size.X,p.Size.Y,p.Size.Z} do assert(x==x and x>0 and x<150,p.Name) end
  end
 end
end
for _,v in forms do
 if not v.world then continue end
 local r=F.make(target,v.id,1,false)
 assert(not r.missing and r.key==v.key and O.get(v.key),v.key)
 local fx=FX.new(target,242)
 F.pose(r,home,0,0,0,0)
 local skeleton=assert(r.skeleton)
 assert(#skeleton.order>=5,v.key)
 local obj={key=v.key,name=v.family..(if v.form~="" then " • "..v.form else ""),id=v.id,parts=read(r.model),hairCF=if skeleton.nodes.Hair then {skeleton.nodes.Hair.world:GetComponents()} else nil,actions={}}
 assert(#obj.parts>=30,v.key.." poucas peças")
 local tones={}
 for _,p in obj.parts do tones[tostring(p.rgb[1])..":"..tostring(p.rgb[2])..":"..tostring(p.rgb[3])]=true end
 local n=0;for _ in pairs(tones) do n+=1 end
 assert(n>=7,v.key.." poucas cores");obj.tones=n
 local kinds={}
 if v.atk>0 then table.insert(kinds,"attack") end
 if v.special then table.insert(kinds,"support") end
 for _,kind in kinds do
  local m=S.new(v.key,kind,Vector3.zero,V(0,0,5.3),Vector3.zAxis,1,false)
  local targets={V(0,1.38,5.3)}
  local maxFX=0;local poses={}
  local initial=nil
  for step=0,120 do
   local t=step*m.plan.duration/120
   local s=S.stage(m,t)
   F.pose(r,s.base,0,0,0,0,nil,s.act)
   S.fade(r.model,s.alpha)
   finite(r.model)
   FX.begin(fx);FX.draw(fx,m,s,r,t,targets);FX.finish(fx)
   assert(fx.n+fx.meshN<=242,v.key.." FX budget")
   maxFX=math.max(maxFX,fx.n+fx.meshN)
   if step==24 or step==48 or step==72 or step==96 then
    local effectParts={}
    for i=1,fx.n do table.insert(effectParts,fx.parts[i]) end
    table.insert(poses,{t=t,parts=read(r.model),phase=s.phase})
   end
  end
  local s=S.stage(m,m.plan.contact)
  F.pose(r,s.base,0,0,0,0,nil,s.act);S.fade(r.model,s.alpha)
  assert(s.phase=="IMPACT",v.key)
  FX.begin(fx);FX.draw(fx,m,s,r,m.plan.contact,targets);FX.finish(fx)
  local ep={}
  for i=1,fx.n do
   local p=fx.parts[i]
   table.insert(ep,{name=p.Name,shape=p.Shape.Name,cf={p.CFrame:GetComponents()},size={p.Size.X,p.Size.Y,p.Size.Z},rgb={p.Color.R,p.Color.G,p.Color.B},alpha=p.Transparency})
  end
  local contact={parts=read(r.model),fx=ep,t=m.plan.contact,hairCF=if skeleton.nodes.Hair then {skeleton.nodes.Hair.world:GetComponents()} else nil}
  local endSample=S.stage(m,m.plan.duration)
  assert((endSample.base.Position-m.src).Magnitude<.025,v.key.." retorno")
  assert(maxFX>0,v.key.." efeito ausente")
  local mobile=FX.new(target,136)
  for step=0,30 do
   local t=step*m.plan.duration/30
   local s=S.stage(m,t)
   F.pose(r,s.base,0,0,0,0,nil,s.act)
   FX.begin(mobile);FX.draw(mobile,m,s,r,t,targets);FX.finish(mobile)
   assert(mobile.n+mobile.meshN<=136,v.key)
  end
  FX.clear(mobile)
  table.insert(obj.actions,{kind=kind,contact=contact,maxFX=maxFX,duration=m.plan.duration,poses=poses})
 end
 FX.clear(fx)
 table.insert(output,obj)
 r.model:Destroy()
end
print(serde.encode("json",output))
'''
if __name__=='__main__':
 rows=json.loads(run(code))
 assert len(rows)==12 and sum(len(x['actions']) for x in rows)==13
 path=ROOT/'Originais3D'/'Previas143'/'amostras.json';path.parent.mkdir(exist_ok=True)
 path.write_text(json.dumps(rows,separators=(',',':')))
 for row in rows:
  print(row['key'],len(row['parts']),"peças",row['tones'],"tons",[(a['kind'],a['duration'],a['contact']['t'],a['maxFX']) for a in row['actions']])
 print("12 modelos, 13 ações, 1976 quadros, orçamento desktop/toque e retorno. Execução offline.")
