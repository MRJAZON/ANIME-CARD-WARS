--!strict
-- Instala as esculturas antes do RPC. Nunca move nem edita os originais do mapa.
local RS=game:GetService("ReplicatedStorage")
local Elenco=require(script.Parent.Elenco)
local function folder(parent:Instance,name:string):Folder?
 local old=parent:FindFirstChild(name)
 if old then
  if old:IsA("Folder") then return old end
  warn("[ANIME] Caminho de asset ocupado por objeto incompatível: "..old:GetFullName());return nil
 end
 local f=Instance.new("Folder");f.Name=name;f.Parent=parent;return f
end
local function install(troops:Folder,entry:Elenco.Form,pack:Instance)
 local family=folder(troops,entry.key);if not family then return end
 local dst=folder(family,"Model");if not dst then return end
 local branch=pack:FindFirstChild(entry.key)
 local src=branch and branch:FindFirstChild("Model")
 if entry.key=="NarutoSage" then
  if src then
   for _,item in ipairs(src:GetChildren()) do
    if item:IsA("ModuleScript") and not dst:FindFirstChild(item.Name) then item.Parent=dst end
   end
  end
  return
 end
 local prior=dst:FindFirstChild(entry.model)
 if prior and prior:IsA("Model") and prior:GetAttribute("AnimeKey")==entry.key and prior:GetAttribute("AnimePack")==135 and prior:GetAttribute("AnimeParts")==#prior:GetChildren() then return end
 local model=src and src:FindFirstChild(entry.model)
 if not model or not model:IsA("Model") or not model.Archivable or model:GetAttribute("AnimeKey")~=entry.key or model:GetAttribute("AnimeParts")~=#model:GetChildren() then
  warn("[ANIME] Pacote incompleto em "..entry.key..". Usando a geometria nativa do cliente.")
  return
 end
 if prior then
  local backup=folder(pack,"Preservados");if not backup then return end
  prior.Parent=backup
 end
 -- Inserir pelo Workspace pode deslocar todo o pacote. O marcador conserva o piso.
 local base=model:FindFirstChild("AnimeBaseV135",true)
 if base and base:IsA("Attachment") and base.Parent and base.Parent:IsA("BasePart") then
  local origin=base.Parent.CFrame*base.CFrame
  if origin.Position.Magnitude>.0001 or origin.UpVector.Y<.9999 or origin.RightVector.X<.9999 then
   model.WorldPivot=origin
   model:PivotTo(CFrame.identity)
  end
 end
 model.WorldPivot=CFrame.identity
 model.Parent=dst
end
local function prepareOne(troops:Folder,entry:Elenco.Form)
 local key,name=entry.key,entry.model
 local existing=troops:FindFirstChild(key)
 local models=existing and existing:FindFirstChild("Model")
 local supplied=models and models:FindFirstChild(name)
 if supplied then
  if not supplied:IsA("Model") or not supplied.Archivable or not supplied:FindFirstChildWhichIsA("BasePart",true) then
   warn("[ANIME] Confira o tipo, as peças e Archivable de "..supplied:GetFullName())
  end
  return
 end
 local source=workspace:FindFirstChild(name,true)
 if not source or not (source:IsA("Model") or source:IsA("BasePart")) then
  if key=="NarutoSage" then warn("[ANIME] Naruto_Sage_R6 ausente no lugar. O cliente tentará a malha empacotada.") end
  return
 end
 local family=folder(troops,key);if not family then return end
 local modelFolder=folder(family,"Model");if not modelFolder then return end
 local ok,copy=pcall(function() return source:Clone() end)
 if not ok or not copy then warn("[ANIME] Não foi possível clonar "..name..". Confira Archivable.");return end
 local model:Model
 if copy:IsA("Model") then model=copy else
  model=Instance.new("Model");model.Name=name
  for attribute,value in pairs(copy:GetAttributes()) do model:SetAttribute(attribute,value) end
  copy.Parent=model
 end
 local count=0
 for _,obj in ipairs(model:GetDescendants()) do
  if obj:IsA("LuaSourceContainer") or obj:IsA("Humanoid") or obj:IsA("AnimationController")
    or (key=="NarutoSage" and (obj:IsA("JointInstance") or obj:IsA("Constraint"))) then obj:Destroy()
  elseif obj:IsA("BasePart") then
   count+=1;obj.Anchored=true;obj.CanCollide=false;obj.CanTouch=false;obj.CanQuery=false;obj.Massless=true
  end
 end
 if count==0 then model:Destroy();warn("[ANIME] "..name.." sem peças.");return end
 model.Parent=modelFolder
 print("[ANIME] Material disponível para os clientes: "..model:GetFullName().." ("..count.." peças)")
end
local function prepare()
 local assets=folder(RS,"Assets");if not assets then return end
 local troops=folder(assets,"Troops");if not troops then return end
 local pack=RS:FindFirstChild("AnimeCarssModelosV135")
 if not pack then warn("[ANIME] AnimeCarssModelosV135 ausente. As formas nativas serão montadas no cliente.") end
 for _,entry in ipairs(Elenco) do
  if pack and entry.world==nil then install(troops,entry,pack) end
  if entry.world==nil and (not pack or entry.key=="NarutoSage") then prepareOne(troops,entry) end
 end
end
return {prepare=prepare}
