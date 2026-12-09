--!strict
-- Testes dentro do motor: sintéticos + asset real quando disponível.
local O=require(script.Parent.OrientacaoPersonagem)
local N=require(script.Parent.NarutoRig)
local A=require(script.Parent.TropasAnime)
local M={}
function M.run():{string}
 for _,degrees in ipairs({-180,-90,-37,0,26,90,180}) do
  local source=CFrame.Angles(0,math.rad(degrees),0).ZVector
  assert(CFrame.Angles(0,O.yawFor(source),0):VectorToWorldSpace(source):Dot(Vector3.zAxis)>.99999)
  for _,dir in ipairs({Vector3.zAxis,-Vector3.zAxis,Vector3.xAxis,-Vector3.xAxis}) do
   assert(O.forward(O.facing(Vector3.zero,dir)):Dot(dir)>.99999)
  end
 end
 local m=Instance.new("Model");local p=Instance.new("Part");p.Anchored=true;p.Parent=m;m.PrimaryPart=p
 local marker=Instance.new("Attachment");marker.Name="AnimeFront";marker.CFrame=CFrame.lookAt(Vector3.zero,Vector3.xAxis);marker.Parent=p
 m:SetAttribute("AnimeYawDegrees",180)
 local correction,method=O.resolve(m);assert(method=="AnimeFront")
 assert(correction:VectorToWorldSpace(Vector3.xAxis):Dot(Vector3.zAxis)>.99999);m:Destroy()
 local result={"28 direções de combate e 7 correções de frente","AnimeFront tem precedência sobre atributo antigo"}
 local template=A.template("Akari@2:2")
 if template then
  local folder=Instance.new("Folder");folder.Parent=workspace
  local ok,err=pcall(function()
   local r=N.make(folder,template,"Teste",1)
   local base=O.facing(Vector3.new(0,100,0),-Vector3.zAxis)
   N.pose(r,base,0,nil,0);local before:{[BasePart]:CFrame}={}
   for _,part in ipairs(r.model:GetDescendants()) do if part:IsA("BasePart") then before[part]=part.CFrame end end
   for _,age in ipairs({0,.45,1.1,2.1,2.65,3.2,3.65,4.25,4.5}) do N.pose(r,base,0,age,0) end
   assert(N.front(r):Dot(-Vector3.zAxis)>.99999)
   for part,pose in pairs(before) do assert((part.CFrame.Position-pose.Position).Magnitude<.001 and part.CFrame.LookVector:Dot(pose.LookVector)>.9999) end
   table.insert(result,"Retorno exato do asset: "..r.status.." / "..r.frontSource)
  end)
  folder:Destroy();if not ok then error(err) end
 else table.insert(result,"Asset real ausente: teste de pose pendente") end
 return result
end
return M
