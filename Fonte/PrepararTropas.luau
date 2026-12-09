--!strict
-- Este módulo é chamado antes da criação do RPC do servidor. Não modifica o modelo original do mapa.
local RS=game:GetService("ReplicatedStorage")
local function folder(parent:Instance,name:string):Folder?
 local old=parent:FindFirstChild(name)
 if old then
  if old:IsA("Folder") then return old end
  warn("[ANIME] Caminho de asset ocupado por objeto incompatível: "..old:GetFullName());return nil
 end
 local f=Instance.new("Folder");f.Name=name;f.Parent=parent;return f
end
local function prepare()
local assets=folder(RS,"Assets");if not assets then return end
local troops=folder(assets,"Troops");if not troops then return end
local naruto=folder(troops,"NarutoSage");if not naruto then return end
local modelFolder=folder(naruto,"Model");if not modelFolder then return end
if modelFolder:FindFirstChild("Naruto_Sage_R6") then return end
local source=workspace:FindFirstChild("Naruto_Sage_R6",true)
if not source or not (source:IsA("Model") or source:IsA("BasePart")) then
 warn("[ANIME] Naruto_Sage_R6 não encontrado. Importe o modelo aprovado no Workspace antes de jogar.");return
end
local ok,copy=pcall(function() return source:Clone() end)
if not ok or not copy then warn("[ANIME] Não foi possível clonar Naruto_Sage_R6; confira Archivable.");return end
local model:Model
if copy:IsA("Model") then model=copy else
 model=Instance.new("Model");model.Name="Naruto_Sage_R6"
 for name,value in pairs(copy:GetAttributes()) do model:SetAttribute(name,value) end
 copy.Parent=model
end
local count=0
for _,obj in ipairs(model:GetDescendants()) do
 if obj:IsA("BaseScript") or obj:IsA("ModuleScript") or obj:IsA("JointInstance") or obj:IsA("Constraint") or obj:IsA("Humanoid") or obj:IsA("AnimationController") then obj:Destroy()
 elseif obj:IsA("BasePart") then
  count+=1;obj.Anchored=true;obj.CanCollide=false;obj.CanTouch=false;obj.CanQuery=false;obj.Massless=true
 end
end
if count==0 then model:Destroy();warn("[ANIME] Naruto sem peças visíveis.");return end
model.Parent=modelFolder
print("[ANIME] Modelo aprovado disponível para os clientes: "..model:GetFullName().." ("..count.." peças)")
end
return {prepare=prepare}
