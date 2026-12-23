"""Amostras dos modelos e movimentos nativos v143 (Lune, não Roblox Studio)."""
from bancada import run

code=r'''
local S=require("./Encenacao")
local G=require("./AnimWest143")
local FX=require("./Efeitos3D")
local V=Vector3.new
local cases={
 {key="TeuchiIchiraku",id="Teuchi@2:1",kinds={"attack","support"}},
 {key="SasoriMarionnette",id="Sasori@1:1",kinds={"attack"}},
 {key="KillerBeeShippuden",id="KillerBee@6:1",kinds={"attack"}},
}
local frames,maxFX=0,0
for _,case in cases do
 local r=F.make(target,case.id,1,false)
 F.pose(r,home,0,0,0,0)
 assert(not r.missing and r.key==case.key)
 local rig=assert(r.skeleton)
 assert(#rig.order>=8)
 if case.key=="SasoriMarionnette" then
  assert(rig.nodes.Tail1 and rig.nodes.Tail1_5 and #rig.nodes.Tail1_5.items>10)
 else
  assert(rig.nodes.RightUpperArm and rig.nodes.RightLowerArm and rig.nodes.LeftUpperLeg and rig.nodes.LeftLowerLeg)
 end
 local nodes=0
 local shades={}
 for _,part in r.model:GetDescendants() do
  if part:IsA("BasePart") then
   nodes+=1
   shades[tostring(part.Color)]=true
  end
 end
 local tones=0
 for _ in shades do tones+=1 end
 assert(nodes>=105 and tones>=12)
 local metric=0
 for _,kind in case.kinds do
  for _,right in {-3,0,3} do
   local m=S.new(case.key,kind,Vector3.zero,V(right,0,5.3),Vector3.zAxis,1,false)
   local dest={V(right,1.38,5.3)}
   for _,limit in {136,242} do
    local pool=FX.new(target,limit)
    local baseline
    local contactPose
    for step=0,90 do
     local t=step*m.plan.duration/90
     local s=S.stage(m,t)
     F.pose(r,s.base,t,0,0,0,nil,s.act)
     local limb=if case.key=="SasoriMarionnette" then rig.nodes.Tail1_5.world else rig.nodes.RightHand.world
     local at=s.base:PointToObjectSpace(limb.Position)
     baseline=baseline or at
     metric=math.max(metric,(at-baseline).Magnitude)
     for _,part in r.model:GetDescendants() do
      if part:IsA("BasePart") then
       local v=part.CFrame.Position
       assert(v.X==v.X and v.Y==v.Y and v.Z==v.Z and v.Magnitude<15,case.key..part.Name)
      end
     end
     FX.begin(pool);FX.draw(pool,m,s,r,t,dest);FX.finish(pool)
     assert(pool.n+pool.meshN<=limit)
     maxFX=math.max(maxFX,pool.n+pool.meshN)
     frames+=1
    end
    FX.clear(pool)
   end
   local c=S.stage(m,m.plan.contact)
   local e=S.stage(m,m.plan.duration)
   assert(c.phase=="IMPACT" and (e.base.Position-m.src).Magnitude<.001)
   local again=S.stage(m,m.plan.contact)
   assert(again.base==c.base)
  end
 end
 assert(metric>.15,case.key)
 print(case.key,"juntas",#rig.order,"peças",nodes,"tons",tones,"deslocamento da ponta",metric)
 r.model:Destroy()
end
print("Quadros de modelo e FX",frames,"máximo de peças",maxFX)
'''
if __name__=="__main__":
 print(run(code))
