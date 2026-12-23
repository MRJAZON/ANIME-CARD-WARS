"""Prévia sem efeitos colaterais e ciclo de vida do guia (Lune; sem Studio)."""
from bancada import run
import bancada
bancada.env += "\nlocal UDim=rb.UDim\n"
print(run(r'''
local R=require("./Regras")
local C=require("./CardCatalog").cards
local H=require("./Habilidades")
local Skills=require("./LuckAndSkills")
local Config=require("./Config")
local Scenario=require("./CenarioLocal")
local P=require("./PreviaCombate")
local Guide=require("./GuiaCombate")
local function new(luck)
 local g=R.new(Config.make("Arena",luck));Scenario.prepare(g);return g
end
local function find(g,owner,lane,kind,destOwner,dest)
 local options=R.options(g,owner,lane,kind)
 for _,d in ipairs(options) do if d.owner==destOwner and d.lane==dest then return d end end
 error("Alvo não disponível")
end
local function compare(g,owner,lane,kind,d)
 local rev,log,prior=g.rev,#g.log,g.players[owner].field[lane].acted
 local hp=g.players[d.owner].hpAtual
 local victim=g.players[d.owner].field[d.lane];local before=if victim then victim.pv else hp
 local actualRng=g.rng;local called=0
 g.rng=function() called+=1;return actualRng() end
 local e=assert(P.describe(g,owner,lane,kind,d))
 assert(g.rev==rev and #g.log==log and g.players[owner].field[lane].acted==prior and called==0)
 assert(g.players[d.owner].hpAtual==hp and (not victim or victim.pv==before))
 g.rng=actualRng
 local a={kind=kind,lane=lane,target=d.lane,targetOwner=d.owner,targetUid=d.uid}
 if kind=="banish" and owner==d.owner then a.ally=true end
 local ok,msg=R.apply(g,owner,g.rev,a);assert(ok,msg)
 local res=assert(g.lastEvent.results)[1]
 if kind=="attack" or kind=="support" then
  local n=math.abs(res.after-res.before)
  assert(n>=e.minimum and n<=e.maximum,e.text)
 end
 return e
end
local n=0
for owner=1,2 do
 for _,luck in {"Desativada","Ativada"} do
  local g=new(luck);if owner==2 then assert(R.apply(g,1,g.rev,{kind="endTurn"})) end
  local foe=3-owner
  local d=find(g,owner,4,"attack",foe,4)
  local e=compare(g,owner,4,"attack",d);assert(e.minimum and e.maximum);n+=1
  g=new(luck);if owner==2 then assert(R.apply(g,1,g.rev,{kind="endTurn"})) end
  for i=4,6 do g.players[foe].field[i]=nil end
  d=find(g,owner,4,"attack",foe,5);assert(d.direct)
  e=compare(g,owner,4,"attack",d);assert(string.find(e.text,"direto"));n+=1
 end
 local g=new("Desativada");if owner==2 then assert(R.apply(g,1,g.rev,{kind="endTurn"})) end
 local d=find(g,owner,19,"support",owner,10)
 local e=compare(g,owner,19,"support",d);assert(e.minimum==2 and e.maximum==2);n+=1
 g=new("Desativada");if owner==2 then assert(R.apply(g,1,g.rev,{kind="endTurn"})) end
 g.players[owner].field[1].charge=H.charge
 d=find(g,owner,1,"banish",3-owner,4)
 e=compare(g,owner,1,"banish",d);assert(string.find(e.text,"Retorna R"));n+=1
 g=new("Desativada");if owner==2 then assert(R.apply(g,1,g.rev,{kind="endTurn"})) end
 assert(P.describe(g,owner,7,"transform",nil).text=="Shukaku · 14 DEF");n+=1
 g=new("Desativada");if owner==2 then assert(R.apply(g,1,g.rev,{kind="endTurn"})) end
 g.players[owner].field[7].id=H.shukaku
 local options,need=R.options(g,owner,7,"attack");assert(need==2)
 local e1,e2=P.describe(g,owner,7,"attack",options[1]),P.describe(g,owner,7,"attack",options[2])
 assert(e1 and e2 and e1.minimum==e1.maximum and e2.minimum==e2.maximum);n+=2
end
local g=new("Desativada")
local d=find(g,1,4,"attack",2,4)
local called=0;Skills.on(g,"onBeforeDamage",function() called+=1;return 100 end)
local e=assert(P.describe(g,1,4,"attack",d))
assert(called==0 and e.uncertain and e.minimum==nil and string.find(e.text,"Base"))
assert(P.describe(g,1,4,"attack",{owner=d.owner,lane=d.lane,uid=99999})==nil)
assert(P.describe(g,1,4,"attack",{owner=2,lane=5,uid=0,direct=true})==nil)
assert(R.apply(g,1,g.rev,{kind="endTurn"}));assert(P.describe(g,1,4,"attack",d)==nil)
print(n.." previsões de ataque/tropa/direto, suporte, banimento, transformação e dois alvos nos dois lados; RNG/hooks não invocados e limites comparados com resultado real")
local scene=Instance.new("Model")
local source=F.part(scene,"source",V(6,.23,6),CFrame.identity,Color3.new())
local a=F.part(scene,"a",V(6,.23,6),CFrame.new(0,0,7),Color3.new())
local b=F.part(scene,"b",V(6,.23,6),CFrame.new(8,0,7),Color3.new())
local guide=Guide.new(scene)
Guide.draw(guide,source,nil,"attack",{{pad=a,point=a.CFrame.Position+V(0,.62,0),text="−5 DEF",selected=true,direct=false},{pad=b,point=b.CFrame.Position+V(0,.62,0),text="−6 DEF",selected=false,direct=false}},nil,false,false)
local beams,bills=0,0
for _,o in ipairs(guide.folder:GetDescendants()) do
 if o:IsA("Beam") then beams+=1 elseif o:IsA("BillboardGui") then bills+=1 end
 assert(not o:IsA("BasePart"),"Guia não deve criar geometria consultável")
end
assert(beams==6 and bills==2 and #guide.attachments==10)
Guide.clear(guide);assert(#guide.attachments==0 and #guide.folder:GetChildren()==0 and #source:GetChildren()==0 and #a:GetChildren()==0 and #b:GetChildren()==0)
Guide.draw(guide,source,nil,"transform",{},"Shukaku · 14 DEF",true,true)
assert(#guide.attachments==1)
Guide.close(guide);assert(#source:GetChildren()==0 and not guide.folder.Parent)
print("Guia: seis feixes/duas setas, duas prévias; sem BasePart consultável; limpeza e modo toque/reduzido")
'''))
