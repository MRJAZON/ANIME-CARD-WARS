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
local A={}
export type Rig=N.Rig
-- duration e impact vêm da linha de tempo compartilhada até existir uma cinemática por personagem.
-- data é o item completo do registro; os outros campos dele só passam a ser lidos na fase 3.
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
-- Monta a tabela da fachada. Um item com problema fica de fora, e as cartas dele usam a figura
-- genérica, como uma carta sem registro; os problemas voltam na lista. Nada aqui interrompe o jogo.
function A.build(entries:{[string]:any}):({[string]:Visual},{string})
 local result:{[string]:Visual}={};local problems:{string}={}
 for key,entry in pairs(entries) do
  local list=A.problems(key,entry)
  if #list==0 then
   result[key]={key=key,asset=entry.asset,attack=entry.attack,duration=Cine.duration,impact=Cine.impact,data=entry}
  else
   for _,p in ipairs(list) do table.insert(problems,p) end
   table.insert(problems,key..": item ignorado; as cartas dele usam a figura genérica")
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
  reported[v]=true;warn("[ANIME] Registro visual: a carta "..id.." aponta para '"..v.."', que não está no registro; ela usa a figura genérica.")
 end
end
function A.definition(id:string):Visual?
 local c=Cards[id];return if c and c.visual then catalog[c.visual] else nil
end
function A.template(id:string):Model?
 local d=A.definition(id);if not d then return nil end
 local assets=RS:FindFirstChild("Assets");local troops=assets and assets:FindFirstChild("Troops")
 local folder=troops and troops:FindFirstChild(d.key);local models=folder and folder:FindFirstChild("Model")
 local m=models and models:FindFirstChild(d.asset)
 -- O servidor normalmente replica o template; alternativa para o teste local sem Streaming.
 if not m then m=workspace:FindFirstChild(d.asset,true) end
 return if m and m:IsA("Model") then m else nil
end
function A.art(id:string):string?
 local m=A.template(id);local value=m and m:GetAttribute("AnimeCardArt")
 if typeof(value)=="string" and string.match(value,"^rbxassetid://%d+$") then return value end
 return nil
end
function A.make(parent:Instance,id:string,scale:number):Rig?
 local d=A.definition(id);if not d then return nil end
 return N.make(parent,A.template(id),d.asset,scale)
end
function A.pose(r:Rig,base:CFrame,t:number,age:number?,hurt:number)
 N.pose(r,base,t,age,hurt)
end
function A.hand(r:Rig):Vector3 return N.hand(r) end
function A.front(r:Rig):Vector3 return N.front(r) end
return A
