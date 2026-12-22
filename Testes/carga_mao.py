"""Carga da pose com 14 cópias simultâneas. Mede Lune, sem GPU ou interface do Studio."""
from offline import run_luau
from fixture_r6 import script,prefix
prefix+='local workspace=Instance.new("Folder")\n'
script+='''
for _,part in parts do model[part.nome]:SetAttribute("AnimeJoint",part.junta) end
model:SetAttribute("AnimeYawDegrees",0)
local portrait=require("./Retrato3D")
local copies={}
local heads={}
local feet={}
local angles={}
local cameras={}
local lowest,highest=1,0
for i=1,14 do
 local rig=N.make(test,model,"Sábio",1)
 assert(rig.rigid and rig.frontSource=="AnimeYawDegrees" and #rig.joints.Head.pieces==3)
 N.pose(rig,CFrame.identity,0,nil,0)
 local camera=Instance.new("Camera")
 local aspect=if i%2==1 then 1.1 else 1.75
 portrait.fit({model=rig.model,base=rig.base,anime=rig},camera,Vector2.new(200*aspect,200))
 cameras[i]=camera
 angles[i]=camera.CFrame
 copies[i]=rig
 feet[i]=rig.model.LeftLeg.CFrame
 heads[i]={low=math.huge,high=-math.huge}
end
for frame=0,300 do
 for i,r in copies do
  N.pose(r,CFrame.identity,frame/30+i*.637,nil,0)
  assert(feet[i]==r.model.LeftLeg.CFrame and angles[i]==cameras[i].CFrame)
  local top=r.model.Hair
  local head=r.model.Head.CFrame.Position.Y
  local h=heads[i];h.low=math.min(h.low,head);h.high=math.max(h.high,head)
  if frame%3==0 then
   local highestPoint=1
   for _,x in {-1,1} do for _,z in {-1,1} do
    local q=angles[i]:PointToObjectSpace(top.CFrame:PointToWorldSpace(top.Size*Vector3.new(x,1,z)*.5))
    local y=.5+q.Y/(2*q.Z*math.tan(math.rad(13)))
    highestPoint=math.min(highestPoint,y)
   end end
   lowest=math.min(lowest,highestPoint);highest=math.max(highest,highestPoint)
  end
 end
end
for i,h in heads do assert(h.high-h.low>.05) end
print(string.format("Margem acima do cabelo, caixas do GLB: %.2f%%..%.2f%%",lowest*100,highest*100))
assert(lowest>.005 and highest<.23)
local times={}
for frame=1,300 do
 local start=os.clock()
 for i,r in copies do N.pose(r,CFrame.identity,frame/30+i*.637,nil,0) end
 times[frame]=1000*(os.clock()-start)
end
table.sort(times)
print(string.format("Lune, 14 rigs, 300 lotes medidos, só N.pose. Mediana %.3f ms, P95 %.3f ms.",times[150],times[285]))
test:Destroy()
'''
run_luau(script,"lune",prefix,lambda n,s:s.replace("chest.Position-scroll.Position","chest.CFrame.Position-scroll.CFrame.Position"))
