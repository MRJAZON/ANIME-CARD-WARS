"""Teste offline de posições de juntas, identidade, FX replayable e orçamento Sky143.
Usa Figuras/Encenacao reais, sem afirmar validação no Roblox Studio."""
import argparse,json
from bancada import run
p=argparse.ArgumentParser()
p.add_argument('--export')
args=p.parse_args()
script=r'''
local S=require("./Encenacao")
local X=require("./FXSky143")
local entries={
 {"Konan@7:1","KonanShippuden","attack"},
 {"Kaguya@7:1","KaguyaOtsutsuki","support"},
 {"Shikamaru@4:1","ShikamaruShippuden","support"},
}
local rows={}
local function coords(r)
 local out={}
 for _,p in r.model:GetDescendants() do
  if p:IsA("BasePart") then
   local c={p.CFrame:GetComponents()};for _,x in c do assert(x==x and math.abs(x)<100) end
   table.insert(out,{name=p.Name,joint=p:GetAttribute("AnimeJoint"),shape=p.Shape.Name,
      cf=c,size={p.Size.X,p.Size.Y,p.Size.Z},rgb={p.Color.R,p.Color.G,p.Color.B}})
  end
 end
 return out
end
for _,e in entries do
 local r=F.make(target,e[1],1,false)
 F.pose(r,home,0,0,0,0)
 local pose=assert(r.skeleton)
 assert(#pose.order>=17)
 local rowsPart=coords(r);local hairWorld={pose.nodes.Hair.world:GetComponents()}
 local hair=0;local hairTones={}
 for _,p in rowsPart do
  if p.joint=="Hair" then hair+=1;hairTones[table.concat(p.rgb,",")]=true end
 end
 assert(hair>=25)
 local toneCount=0;for _ in pairs(hairTones) do toneCount+=1 end
 assert(toneCount>=4)
 local idleHand=F.emitter(r,"RightHand")
 local maxMotion=0;local minimumFloor=math.huge;local maxFX=0;local maxMobile=0
 local poses={}
 for _,offset in {-3,0,3} do
  local dest=V(offset,0,5.3)
  local move=S.new(e[2],e[3],Vector3.zero,dest,Vector3.zAxis,1,false)
  local function sample(t)
   local s=S.stage(move,t);F.pose(r,s.base,t,0,0,0,nil,s.act);return s
  end
  for frame=0,math.ceil(move.plan.duration*60) do
   local t=math.min(frame/60,move.plan.duration)
   local s=sample(t)
   local hand=F.emitter(r,"RightHand")
   maxMotion=math.max(maxMotion,(hand-idleHand).Magnitude)
   for _,node in {pose.nodes.RightFoot,pose.nodes.LeftFoot} do
    for _,item in node.items do
     local p=item.part;local c=p.CFrame;local h=p.Size*.5
     local y=c.Y-(math.abs(c.RightVector.Y)*h.X+math.abs(c.UpVector.Y)*h.Y+math.abs(c.LookVector.Y)*h.Z)
     minimumFloor=math.min(minimumFloor,y)
    end
   end
   for _,rich in {true,false} do
    local num=0
    X.draw(function(_,_,c,size,_,alpha)
      if alpha>=.995 then return end
      num+=1;for _,v in {c:GetComponents()} do assert(v==v and math.abs(v)<100) end
      assert(size.X>0 and size.Y>0 and size.Z>0)
    end,{rich=rich},move,s,r,t,{dest+V(0,1.38,0)})
    if rich then maxFX=math.max(maxFX,num) else maxMobile=math.max(maxMobile,num) end
   end
  end
  local a=sample(move.plan.contact)
  assert(a.phase=="IMPACT")
  local at=F.emitter(r,"RightHand")
  if e[2]=="ShikamaruShippuden" then local gap=(at-F.emitter(r,"LeftHand")).Magnitude;assert(gap>.18 and gap<.38,"selo"..gap) end
  sample(0);sample(move.plan.contact)
  assert((at-F.emitter(r,"RightHand")).Magnitude<.001,"determinismo")
  if offset==0 then table.insert(poses,{phase="CONTACT",parts=coords(r),hairWorld={pose.nodes.Hair.world:GetComponents()}}) end
 end
 if e[2]=="ShikamaruShippuden" then
  F.pose(r,home,0,0,0,0)
  local head=pose.nodes.Head.world:PointToWorldSpace(pose.nodes.Head.pivot)
  r.model:SetAttribute("AnimeShadowActive",true)
  F.pose(r,home,0,0,0,0)
  local crouched=pose.nodes.Head.world:PointToWorldSpace(pose.nodes.Head.pivot)
  assert(head.Y-crouched.Y>.28,"postura de sombra")
  table.insert(poses,{phase="SHADOW",parts=coords(r),hairWorld={pose.nodes.Hair.world:GetComponents()}})
  r.model:SetAttribute("AnimeShadowActive",false)
 end
 assert(maxMotion>.25 and maxFX>15 and maxFX<=242 and maxMobile<=136,e[2])
 assert(minimumFloor>-.015,e[2]..":"..minimumFloor)
 table.insert(rows,{key=e[2],hair=hair,hairTones=toneCount,motion=maxMotion,minFloor=minimumFloor,fx=maxFX,mobile=maxMobile,idle=rowsPart,hairWorld=hairWorld,poses=poses})
 r.model:Destroy()
end
print(serde.encode("json",rows))
'''
rows=json.loads(run(script))
for row in rows:print(row['key'], 'hair segments',row['hair'],'tones',row['hairTones'],'hand range',round(row['motion'],3),'floor',round(row['minFloor'],3),'max FX',row['fx'],'mobile',row['mobile'])
if args.export:
    open(args.export,'w').write(json.dumps(rows,ensure_ascii=False))
