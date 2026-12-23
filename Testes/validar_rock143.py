"""Teste de geometria/articulação e efeitos dos três novos visuais, sem Roblox Studio."""
from bancada import run
src=r'''
local S=require("./Encenacao")
local G=require("./AnimRock143")
local FX=require("./Efeitos3D")
local ids={JirayaClassico="Jiraya@5:1",SasukeShippuden="Sasuke@8:1",Tobi="Tobi@8:1"}
local timing={JirayaClassico={3,1.98},SasukeShippuden={2.32,1.45},Tobi={2.85,1.91}}
local frames,pieces=0,0
local function near(a,b)
 assert((a.Position-b.Position).Magnitude<.0001)
 assert((a.LookVector-b.LookVector).Magnitude<.0001)
 assert((a.UpVector-b.UpVector).Magnitude<.0001)
end
for key,id in ids do
 local r=F.make(target,id,1,false)
 F.pose(r,home,0,0,0,0)
 local rig=assert(r.skeleton,key)
 assert(#rig.order>=22 and rig.nodes.Hair and rig.nodes.RightUpperArm and rig.nodes.LeftUpperLeg)
 assert(#rig.nodes.Hair.items>=15)
 local baseline=F.emitter(r,"RightHand")
 local n=0;local pivotMax=0
 for _,offset in {0,2.8,-2.8} do
  local m=S.new(key,"attack",V(0,0,0),V(offset,0,5.3),Vector3.zAxis,1,false)
  assert(m.plan.duration==timing[key][1] and m.plan.contact==timing[key][2],key)
  local function poseAt(t,clock)
   local s=S.stage(m,t);F.pose(r,s.base,clock,0,0,0,nil,s.act)
   return s
  end
  for _,limit in {136,242} do
   local pool=FX.new(target,limit)
   for i=0,math.floor(m.plan.duration*30) do
    local t=i/30
    local s=poseAt(t,t)
    assert(s.base.Position.Magnitude<8.5)
    assert(s.alpha>=0 and s.alpha<=1)
    local grip=F.emitter(r,"RightHand")
    local localDiff=(s.base:PointToObjectSpace(grip)-baseline).Magnitude
    pivotMax=math.max(pivotMax,localDiff)
    for _,part in r.model:GetDescendants() do
     if part:IsA("BasePart") then
      local v=part.CFrame.Position
      assert(v.X==v.X and v.Y==v.Y and v.Z==v.Z)
      assert(v.Magnitude<12,key..part.Name)
     end
    end
    FX.begin(pool);FX.draw(pool,m,s,r,t,{});FX.finish(pool)
    assert(pool.n+pool.meshN<=limit)
    pieces=math.max(pieces,pool.n+pool.meshN)
    frames+=1
   end
   FX.clear(pool)
  end
  poseAt(m.plan.contact,4)
  local grip,chest,root=rig.nodes.RightHand.world,rig.nodes.UpperTorso.world,rig.nodes.Root.world
  poseAt(m.plan.release,4.085)
  near(grip,rig.nodes.RightHand.world);near(chest,rig.nodes.UpperTorso.world);near(root,rig.nodes.Root.world)
  local function sampled(fps)
   for i=0,math.floor(m.plan.contact*fps) do poseAt(i/fps,3+i/fps) end
   poseAt(m.plan.contact,3+m.plan.contact)
   return rig.nodes.RightHand.world
  end
  local g30=sampled(30);local g60=sampled(60);near(g30,g60)
  local last=poseAt(m.plan.duration,8)
  assert(last.base.Position.Magnitude<.0001 and last.alpha<.001)
 end
 assert(pivotMax>.35,key)
 local short=S.new(key,"attack",Vector3.zero,V(0,0,5),Vector3.zAxis,1,true)
 assert(short.plan.contact==.23 and short.plan.duration==.65)
 local s=S.stage(short,.23);assert(not G.pose(rig,key,s.base,.23,0,0,s.act))
 print(key,"juntas",#rig.order,"mechas",#rig.nodes.Hair.items,"movimento local",pivotMax)
end
print("Quadros efetivos:",frames,"máximo FX:",pieces)
'''
if __name__=='__main__': print(run(src))
