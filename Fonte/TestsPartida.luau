--!strict
-- Leitura da partida em andamento no cliente. Sem RPC, sem criar outras figuras.
local Run=game:GetService("RunService")
local Players=game:GetService("Players")
local A=require(script.Parent.TropasAnime)
local E=require(script.Parent.Elenco)
local M={}
function M.run():{string}
 assert(Run:IsStudio() and Run:IsClient(),"Use o cliente durante Play")
 local scene=assert(workspace:FindFirstChild("AnimeCarss_MesaLocal"),"Abra uma partida primeiro")
 local gui=(Players.LocalPlayer :: Player):WaitForChild("PlayerGui"):WaitForChild("AnimeCarssHUD",3)
 local hand=gui and gui:FindFirstChild("Mão",true)
 local log:{string}={}
 local pieces:{[Model]:{[BasePart]:CFrame}}={}
 local seen:{[string]:boolean}={}
 for _,v in ipairs(E) do
  table.insert(log,A.diagnose(v.id))
 end
 local function record(model:Model,field:boolean)
  local start:{[BasePart]:CFrame}={}
  local uid=model:GetAttribute("AnimeUID")
  if field then
   local slot=tostring(model:GetAttribute("Dono")).."/"..tostring(model:GetAttribute("Coluna"))
   assert(not seen[slot],"Casa duplicada "..slot)
   seen[slot]=true
  end
  for _,p in ipairs(model:GetDescendants()) do
   if p:IsA("BasePart") and p.Transparency<.95 and not p:GetAttribute("Auxiliar") then
    assert(p.Anchored and not p.CanCollide,model.Name.." com física ativa")
    if field then
     assert(p.CanQuery and p:GetAttribute("Coluna")==model:GetAttribute("Coluna") and p:GetAttribute("Lado")==model:GetAttribute("Lado"),"Seleção inválida em "..tostring(uid))
    end
    start[p]=p.CFrame
   end
  end
  pieces[model]=start
 end
 for _,m in ipairs(scene:GetChildren()) do
  if m:IsA("Model") and m:GetAttribute("AnimeUID") and m:GetAttribute("Visual") then record(m,true) end
 end
 if hand and hand:IsA("ScrollingFrame") then
  for _,m in ipairs(hand:GetDescendants()) do
   if m:IsA("Model") and m:GetAttribute("AnimeRetrato") and A.definition(m.Name) then
    local vp=m:FindFirstAncestorWhichIsA("ViewportFrame")
    if vp and vp.CurrentCamera and vp.AbsolutePosition.X<hand.AbsolutePosition.X+hand.AbsoluteSize.X and vp.AbsolutePosition.X+vp.AbsoluteSize.X>hand.AbsolutePosition.X then record(m,false) end
   end
  end
 end
 task.wait(.73)
 for m,start in pairs(pieces) do
  local n,moved=0,0
  for part,pose in pairs(start) do
   n+=1
   if part.Parent and part.CFrame~=pose then moved+=1 end
  end
  local label=if m:GetAttribute("AnimeRetrato") then "Mão" else "Campo"
  table.insert(log,string.format("%s %s · %d/%d peças mudaram de pose%s",label,m.Name,moved,n,if moved==0 then " · verificar visibilidade e animação" else ""))
 end
 if not next(pieces) then table.insert(log,"Nenhuma das 15 formas visível. Confira a mão e o campo.") end
 return log
end
return M
