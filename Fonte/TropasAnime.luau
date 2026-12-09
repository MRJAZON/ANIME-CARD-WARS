--!strict
-- Registro visual extensível; não altera regras ou resultados da partida.
local RS=game:GetService("ReplicatedStorage")
local Cards=require(script.Parent.CardCatalog).cards
local N=require(script.Parent.NarutoRig)
local A={}
local Cine=require(script.Parent.Cinematica)
export type Rig=N.Rig
export type Visual={key:string,asset:string,attack:string,duration:number,impact:number}
local catalog:{[string]:Visual}={
 NarutoSage={key="NarutoSage",asset="Naruto_Sage_R6",attack="Rasengan",duration=Cine.duration,impact=Cine.impact},
}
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
