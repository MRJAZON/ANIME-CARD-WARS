--!strict
-- Fachada do registro visual para Figuras, Mao3D, Mesa3D e Retrato3D. Os itens vêm do CatalogoVisual;
-- aqui entra só o que depende do cliente: o efeito de ataque (AtaquesAnime) e a linha de tempo
-- (Cinematica). Não altera regras ou resultados da partida.
local RS=game:GetService("ReplicatedStorage")
local Cards=require(script.Parent.CardCatalog).cards
local N=require(script.Parent.NarutoRig)
local Cine=require(script.Parent.Cinematica)
local Catalogo=require(script.Parent.CatalogoVisual)
local Attacks=require(script.Parent.AtaquesAnime)
local Local=require(script.Parent.SageLocal)
local Originals=require(script.Parent.Originais)
local A={}
export type Rig=N.Rig
-- A fachada preserva os tempos aprovados do Sábio. Coreografias controla as outras sequências.
export type Visual={key:string,asset:string,attack:string,duration:number,impact:number,data:Catalogo.Personagem}
-- Problemas de um item: os do registro e o efeito de ataque, que só o cliente conhece.
function A.problems(key:string,entry:any):{string}
 local list=Catalogo.problems(key,entry)
 local attack=if typeof(entry)=="table" then entry.attack else nil
 if typeof(attack)=="string" and attack~="" and not Attacks.supports(attack) then
  table.insert(list,key..": o efeito de ataque '"..attack.."' não existe em AtaquesAnime")
 end
 return list
end
-- Um item inválido deixa a ficha disponível e registra o motivo da exclusão visual.
function A.build(entries:{[string]:any}):({[string]:Visual},{string})
 local result:{[string]:Visual}={};local problems:{string}={}
 for key,entry in pairs(entries) do
  local list=A.problems(key,entry)
  if #list==0 then
   result[key]={key=key,asset=entry.asset,attack=entry.attack,duration=Cine.duration,impact=Cine.impact,data=entry}
  else
   for _,p in ipairs(list) do table.insert(problems,p) end
   table.insert(problems,key..": item ignorado; as cartas dele usam apenas a ficha técnica")
  end
 end
 return result,problems
end
local catalog,problems=A.build(Catalogo.entries)
for _,p in ipairs(problems) do warn("[ANIME] Registro visual: "..p) end
local reported:{[string]:boolean}={}
for id,c in pairs(Cards) do
 local v=c.visual
 if v and not catalog[v] and not reported[v] then
  reported[v]=true;warn("[ANIME] Registro visual: a carta "..id.." aponta para '"..v.."', que não está no registro; ela usa apenas a ficha técnica.")
 end
end
function A.definition(id:string):Visual?
 local c=Cards[id];return if c and c.visual then catalog[c.visual] else nil
end
local cache:{[string]:Model}={}
local retry:{[string]:number}={}
function A.refresh()
 table.clear(cache);table.clear(retry)
end
local function source(id:string):(Model?,string)
 local d=A.definition(id);if not d then return nil,"legado" end
 local assets=RS:FindFirstChild("Assets");local troops=assets and assets:FindFirstChild("Troops")
 local folder=troops and troops:FindFirstChild(d.key);local models=folder and folder:FindFirstChild("Model")
 local supplied=models and models:FindFirstChild(d.asset)
 -- Um pacote atrasado, uma placa homônima ou um modelo parcialmente replicado
 -- não devem ocupar a carta. A cópia local tem as mesmas juntas da matriz.
 if d.key~="NarutoSage" then
  if supplied and supplied:IsA("Model") and supplied.Archivable and supplied:GetAttribute("AnimePack")==135
   and supplied:GetAttribute("AnimeKey")==d.key and supplied:GetAttribute("AnimeOriginal")
   and supplied:GetAttribute("AnimeParts")==#supplied:GetChildren() and supplied:GetAttribute("AnimeNodes")==#supplied:GetDescendants() then
   return supplied,"ReplicatedStorage v135"
  end
  local native=Originals.get(d.key)
  if native then return native,"Modelo adaptado · "..tostring(Originals.name(d.key)) end
 end
 -- O R6 precisa de segmentos independentes. Ignore placas ou uma importação incompleta.
 local function usable(item:Instance?):Model?
  if not item or not item:IsA("Model") or not item.Archivable then return nil end
  local count=0
  for _,part in ipairs(item:GetDescendants()) do
   if part:IsA("BasePart") and part.Archivable and part.Transparency<.95 and part:GetAttribute("Auxiliar")~=true then
    count+=1
    if count>=4 then return item end
   end
  end
  return nil
 end
 local ready=usable(supplied)
 if ready then return ready,if ready:GetAttribute("AnimeLocal") then Local.status() else "ReplicatedStorage" end
 local raw=cache[d.key]
 if raw and raw:IsDescendantOf(workspace) then return raw,"Workspace" end
 if (retry[d.key] or 0)<=os.clock() then
  retry[d.key]=os.clock()+1
  local found=usable(workspace:FindFirstChild(d.asset,true))
  if found then cache[d.key]=found;return found,"Workspace" end
 end
 return Local.get(),Local.status()
end
function A.preload()
 require(script.Parent.Cabelos).preload()
 local m=source("Akari@2:2")
 if not m then
  task.spawn(function()
   Local.load()
   local localModel=Local.get()
   local assets=RS:FindFirstChild("Assets")
   local troops=assets and assets:FindFirstChild("Troops")
   local folder=troops and troops:FindFirstChild("NarutoSage")
   local dst=folder and folder:FindFirstChild("Model")
   if localModel and dst and not dst:FindFirstChild(localModel.Name) then
    localModel:SetAttribute("AnimeLocal",true);localModel.Parent=dst
   end
  end)
 end
end
function A.template(id:string):Model?
 local m=source(id)
 return m
end
function A.diagnose(id:string):string
 local d=A.definition(id);if not d then return "Legado" end
 local m,status=source(id)
 local path="ReplicatedStorage/Assets/Troops/"..d.key.."/Model/"..d.asset
 if m then
  local _,how=require(script.Parent.OrientacaoPersonagem).resolve(m)
  status=status.." · frente "..how
 end
 local hairStyle=if d.key=="NarutoSage" or d.key=="Shukaku" or require(script.Parent.Cabelos).visualStatus(d.key)=="" then "" else " · "..require(script.Parent.Cabelos).visualStatus(d.key).." · "..require(script.Parent.Cabelos).sourceStatus(d.key)
 return d.key.." · "..status..hairStyle.." · "..path
end
function A.loading(id:string):boolean
 return id=="Akari@2:2" and Local.status()=="carregando"
end
function A.art(id:string):string?
 local m=A.template(id);local value=m and m:GetAttribute("AnimeCardArt")
 if typeof(value)=="string" and string.match(value,"^rbxassetid://%d+$") then return value end
 return nil
end
function A.make(parent:Instance,id:string,scale:number):Rig?
 local d=A.definition(id);if not d then return nil end
 if d.key~="NarutoSage" then return nil end
 local template=A.template(id)
 if not template or not template.Archivable or not template:FindFirstChildWhichIsA("BasePart",true) then return nil end
 return N.make(parent,template,d.asset,scale)
end
function A.pose(r:Rig,base:CFrame,t:number,age:number?,hurt:number)
 N.pose(r,base,t,age,hurt)
end
function A.hand(r:Rig):Vector3 return N.hand(r) end
function A.front(r:Rig):Vector3 return N.front(r) end
return A
