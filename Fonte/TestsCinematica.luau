--!strict
-- Testes executáveis no cliente do Studio. Não simulam uma homologação artística.
local Cine=require(script.Parent.Cinematica)
local Cam=require(script.Parent.CameraAtaque)
local Anime=require(script.Parent.TropasAnime)
local Naruto=require(script.Parent.NarutoRig)
local Avatares=require(script.Parent.Avatares)
local V=Vector3.new
local M={}
function M.run():{string}
 assert(Cine.duration==4.5 and Cine.impact==3.2)
 local a=Cine.sample(0);assert(a.arms==0 and a.charge==0 and a.travel==0)
 assert(Cine.sample(2.1).charge==1 and Cine.sample(2.65).travel==0)
 assert(Cine.sample(3.2).travel==1 and Cine.sample(3.65).charge==0)
 assert(Cine.sample(4.5).travel==0 and Cine.sample(4.5).arms==0 and Cine.sample(4.5).close==0)
 local source=V(0,1.4,0);local target=V(0,1.4,8)
 assert((Cam.travel(source,target,0)-source).Magnitude<.001)
 assert((Cam.travel(source,target,3.2)-target).Magnitude>1)
 assert((Cam.travel(source,target,4.5)-source).Magnitude<.001)
 local folder=Instance.new("Model");folder.Name="Teste cinematográfico";folder.Parent=workspace
 local ok,result=pcall(function()
  local template=assert(Anime.template("Akari@2:2"),"Importe Naruto_Sage_R6 antes de testar")
  local rig=Naruto.make(folder,template,"Teste Naruto",1);assert(rig.available)
  local base=CFrame.new(0,100,0);Naruto.pose(rig,base,0,nil,0)
  local before:{[BasePart]:CFrame}={}
  for _,p in ipairs(rig.model:GetDescendants()) do if p:IsA("BasePart") then before[p]=p.CFrame end end
  for _,age in ipairs({.45,1.1,2.1,2.65,3.2,3.65,4.25,4.5}) do Naruto.pose(rig,base,0,age,0);assert(rig.root.CFrame==base) end
  for part,pose in pairs(before) do assert((part.CFrame.Position-pose.Position).Magnitude<.001 and part.CFrame.LookVector:Dot(pose.LookVector)>.9999) end
  local bot=Avatares.make(folder,nil,"BotTeste")
  Avatares.pose(bot,CFrame.new(0,100,-11),0,0,0);task.wait(1)
  Avatares.pose(bot,CFrame.new(0,100,-11),1,0,0)
  assert(bot.chair.Parent==folder)
  local count=0
  for _,obj in ipairs((bot.model or bot.fallback.model):GetDescendants()) do if obj:IsA("BasePart") and string.match(obj.Name,"^Carta física") then count+=1 end end
  assert(count==3);Avatares.destroy(bot)
  return {"Cronograma e deslocamento", "Retorno exato à pose com tempo idle igual", "Cadeira e três cartas", "Rig: "..rig.status}
 end)
 folder:Destroy();if not ok then error(result) end;return result
end
return M
