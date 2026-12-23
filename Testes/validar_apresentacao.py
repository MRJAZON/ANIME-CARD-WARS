"""Provas matemáticas e RBXMX com Lune. Não substitui Studio, UI real, física ou rede."""
from offline import run_luau,ROOT
import json,re
prefix='''
local rb=require("@lune/roblox")
local Vector3,Vector2,CFrame,Color3,Instance,Enum=rb.Vector3,rb.Vector2,rb.CFrame,rb.Color3,rb.Instance,rb.Enum
local UDim2,ColorSequence,ColorSequenceKeypoint=rb.UDim2,rb.ColorSequence,rb.ColorSequenceKeypoint
local NumberSequence,NumberSequenceKeypoint=rb.NumberSequence,rb.NumberSequenceKeypoint
local workspace=Instance.new("Folder")
local game={GetService=function(_,name) if name=="UserInputService" then return {TouchEnabled=false} end return Instance.new("Folder") end}
local warn=print
'''
def prepare(name,s):
    if name=='TestsVisaoEstrategica':
        s=s[:s.index('local function cornersOf')]+'return mathCases()\n'
        s=re.sub(r'local (A|Scene|R|Config)=require.*','',s)
    if name=='TestsCinematica':
        s=s[:s.index(' local folder=Instance.new')]+' return "Cinemática e trajetória verificadas"\nend\nreturn M\n'
        s=re.sub(r'local (Avatares|Naruto|Anime)=require.*','',s)
    if name=="PrepararTropas":
        s=s.replace('local RS=game:GetService("ReplicatedStorage")','local RS=Instance.new("Folder")')
        s=s.replace('return {prepare=prepare}', 'return {prepare=prepare,RS=RS,world=workspace}')
    if name=="OrientacaoPersonagem": s=s.replace("marker.WorldCFrame","(marker.Parent.CFrame*marker.CFrame)")
    return s

# Implementações só do que falta ao Lune para o boneco de caixas com PrimaryPart.
script='''
rb.implementMethod("Model","GetPivot",function(m) return m.PrimaryPart.CFrame end)
rb.implementMethod("Model","PivotTo",function(m,dest)
 local delta=dest*m:GetPivot():Inverse()
 for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.CFrame=delta*p.CFrame end end
end)
rb.implementMethod("Model","GetScale",function(m) return m:GetAttribute("EscalaTeste") or 1 end)
rb.implementMethod("Model","ScaleTo",function(m,value)
 local scale=value/m:GetScale()
 local center=m:GetPivot().Position
 for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then
  p.Size=p.Size*scale
  p.CFrame=p.CFrame+(p.CFrame.Position-center)*(scale-1)
 end end
 m:SetAttribute("EscalaTeste",value)
end)
local fs=require("@lune/fs")
for _,file in ipairs({...}) do
 local list=rb.deserializeModel(fs.readFile(file))
 assert(#list==1 and list[1]:IsA("Folder"))
 local n=0
 for _,child in ipairs(list[1]:GetChildren()) do
  local ext=if child:IsA("LocalScript") then ".client" elseif child:IsA("Script") then ".server" else ""
  assert(child.Source==fs.readFile("Fonte/"..child.Name..ext..".luau"),child.Name)
  n+=1
 end
 print(file,n,"fontes conferidos após desserialização")
end
-- Caixas temporárias para testar os caminhos de instalação sem depender do lugar.
local prepare=require("./PrepararTropas")
local entries=require("./Elenco")
for _,item in ipairs(entries) do
 local m=Instance.new("Model");m.Name=item.model;m.Parent=prepare.world
 local part=Instance.new("Part");part.Name="Teste";part.Parent=m
 local code=Instance.new("Script");code.Parent=m
end
prepare.prepare()
local troops=prepare.RS.Assets.Troops
for _,item in ipairs(entries) do
 local source=prepare.world[item.model]
 local clone=troops[item.key].Model[item.model]
 assert(source~=clone and source:FindFirstChildOfClass("Script") and not clone:FindFirstChildOfClass("Script"))
 assert(clone.Teste.Anchored and not clone.Teste.CanQuery and not clone.Teste.CanCollide)
end
local existing=troops.NarutoSage.Model.Naruto_Sage_R6
prepare.prepare()
assert(existing==troops.NarutoSage.Model.Naruto_Sage_R6 and #troops:GetChildren()==15)
print("15 caminhos de material, isolamento e reuso confirmados")
local art=require("./ArteHUD")
for name,d in pairs(require("./ArteDados").images) do
 assert(buffer.len(art.decode(name))==d.w*d.h*4)
 local panel=art.draw(workspace,name,0,0,1,1)
 assert(if name=="Letreiro" then #panel:GetDescendants()>100 else panel:FindFirstChildWhichIsA("UIGradient",true)~=nil)
 local other=art.draw(workspace,name,0,0,1,1)
 assert(#panel:GetDescendants()==#other:GetDescendants())
 panel:Destroy();other:Destroy()
end
local units=0
for _,name in ipairs({"Painel","Botao","Primario","Inativo","Tipo1","Tipo2","Tipo3","Tipo4"}) do
 local box=art.draw(workspace,name,0,0,1,1,.38)
 assert(#box:GetChildren()==18 and box:FindFirstChildWhichIsA("UIGradient",true))
 box:Destroy();units+=1
end
local mana=art.mana(workspace,0,0,1,1,9)
local before=mana.Size
for _,n in ipairs({9,10,100}) do
 art.balance(mana,n,-1,true)
 assert(mana.Saldo.Text==tostring(n) and mana.Size==before)
end
print("Texturas decodificadas, alternativa nativa, "..units.." molduras e mana de 1–3 dígitos")
local cues=require("./Coreografias")
local impact=require("./Impactos")
for name,n in pairs({NarutoBaryon=3,Shukaku=3,HakuEdo=3,TsunadeGuerra=2}) do
 local times=cues.beats(name,"attack")
 assert(#times==n and times[n]==1)
 for i=2,n do assert(times[i-1]<times[i]) end
end
for i=1,3 do
 local r={change="damage",direct=false,id="Goro@6:"..i}
 assert(impact.guarded(r));r.change="heal";assert(not impact.guarded(r))
end
print("Sequência de pulsos e condição de defesa das três variantes verificadas")
print(require("./TestsVisaoEstrategica"))
print(require("./TestsCinematica").run())
for _,suite in ipairs({"TestsCatalogoVisual","TestsOrientacao","TestsPoseR6"}) do
 print(table.concat(require("./"..suite).run()," | "))
end
local P=require("./PosicoesArena")
local E=require("./EnquadramentoCamera")
for _,size in ipairs({Vector2.new(1366,768),Vector2.new(1920,1080),Vector2.new(844,390),Vector2.new(390,844)}) do
 local rival={height=6.6,width=6.8,gap=1.8}
 for n=2,4 do
  local points=E.strategicPoints(Vector3.zero,n*P.spacing*.5,P.halfDepth,rival)
  local pose=E.strategic(Vector3.zero,n*P.spacing*.5,P.halfDepth,rival,size,58)
  local min,max=1,0
  for _,pt in ipairs(points) do
   local q=pose:PointToObjectSpace(pt)
   local x=.5-q.X*size.Y/(2*q.Z*size.X*math.tan(math.rad(21)))
   min=math.min(min,x);max=math.max(max,x)
  end
  print(string.format("%dx%d · %d mundos · %.1f%% da janela",size.X,size.Y,n,100*(max-min)))
 end
end
'''
paths=json.loads((ROOT/'IMPORTS.json').read_text())
script=script.replace('{...}', '{'+','.join(json.dumps(path) for path in paths)+'}')
run_luau(script,'lune',prefix,prepare)
