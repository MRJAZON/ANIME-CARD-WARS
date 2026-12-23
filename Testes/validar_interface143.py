"""Exercita os caminhos de seleção reais, ficha e texto de resultado v143.
O recorte da camada Roblox substitui somente a criação de instâncias gráficas.
"""
from offline import run_luau

def data_only(name, code):
    if name == 'Inspecao':
        methods=code[code.index('function I.card'):]
        start=code.index('local T=require')
        code=code[start:code.index('function I.stats')]
        code=code.replace('local Portrait=require("./Retrato3D")','')
        return code+'local function show(root,a) return a end\n'+methods
    if name == 'Impactos':
        return 'local I={}\nlocal T=require("./Types")\n'+code[code.index('function I.sasoriLift'):code.index('function I.show')]+'\nreturn I'
    return code

run_luau(r'''
local R=require("./Regras")
local Inspect=require("./Inspecao")
local Alvos=require("./Alvos")
local Impact=require("./Impactos")
local Cards=require("./CardCatalog").cards
local Config=require("./Config")
local g=R.new(Config.make("Arena","Desativada"))
g.choosing=0;g.round=4;g.lanes=24;g.turn=1
for i,p in ipairs(g.players) do p.worlds={2,7,4,3};p.field={};p.away={} end
local function place(owner,lane,id)
 g.serial+=1
 local u={uid=g.serial,owner=owner,lane=lane,id=id,pv=Cards[id].pv,born=2,farmed=0,acted=0}
 g.players[owner].field[lane]=u
 return u
end
local teuchi=place(1,1,"Teuchi@2:1")
local naruto=place(1,4,"Akari@2:1")
local kaguya=place(1,7,"Kaguya@7:1")
local shika=place(1,13,"Shikamaru@4:1")
local enemy=place(2,1,"Akari@2:1")
local nop=function() end
local function info(owner,lane) return assert(Inspect.open(nil,g,owner,lane,1,nop,nop)) end
assert(table.find(info(1,1).actions,"attack") and table.find(info(1,1).actions,"support"))
assert(info(1,1).ability:find("Não acumula") and Inspect.extra(Cards[teuchi.id]):find("4 ESCUDO"))
teuchi.acted=g.round
assert(table.concat(info(1,1).actions)== "support","Ramen disponível mesmo após ataque")
teuchi.acted=0;teuchi.supportRound=g.round-1
assert(table.concat(info(1,1).actions)=="attack" and info(1,1).status:find("Ramen R5"))
teuchi.supportRound=nil
assert(table.concat(info(1,7).actions)=="support")
assert(table.concat(info(1,13).actions)=="support")
assert(Inspect.instruction(Cards[shika.id]):find("inimiga"))
local selection,err=Alvos.begin(g,1,13,"support");assert(not err)
local _,msg=Alvos.toggle(selection,g,1,1,4);assert(not Alvos.action(selection,g,1) and msg)
Alvos.toggle(selection,g,1,2,1)
local a=assert(Alvos.action(selection,g,1))
assert(a.targetOwner==2 and a.targetUid==enemy.uid)
naruto.shield=4;naruto.buffUntil=6;naruto.buffAttack=2
local n=info(1,4)
assert(n.hp==Cards[naruto.id].pv and n.atk==Cards[naruto.id].atk+2 and n.shield==4)
assert(n.status:find("Escudo 4") and n.status:find("ATK"))
naruto.blockedRound=g.round
assert(not table.find(info(1,4).actions,"attack"))
shika.channelUntil=g.round+2;shika.acted=g.round
assert(info(1,13).status:find("Sombras em ação") and #info(1,13).actions==0)
assert(#Inspect.card(nil,"Kaguya@7:1",0,nop).actions==1)
local result={change="shield",before=3,after=3,current={shield=4}}
assert(Impact.resultText(result)=="+4 ESCUDO")
result.change="buff";result.current={buffAttack=2};assert(Impact.resultText(result)=="+2 ATK")
result.change="paralyze";result.current={blockedRound=5};assert(Impact.resultText(result)=="Bloq. R5")
result.change="damage";result.current=nil;result.absorbed=3;assert(Impact.resultText(result)=="ESC −3")
result.after=2;assert(Impact.resultText(result)=="−1 DEF · ESC −3")
result.dodged=true;assert(Impact.resultText(result)=="Esquiva")
local peak,angle,push=Impact.sasoriLift(.87,false)
assert(peak==2.45 and angle==-.92 and push==.33)
local previous=0
for i=0,62 do local h=Impact.sasoriLift(i/100,false);assert(h==0) end
for i=63,87 do local h=Impact.sasoriLift(i/100,false);assert(h>=previous);previous=h end
for i=88,100 do local h=Impact.sasoriLift(i/100,false);assert(h<=previous);previous=h end
assert(previous==0)
for i=0,120 do local h,r,z=Impact.sasoriLift(i/100,true);assert(h==0 and r==0 and z==0) end
print("Sasori: ascensão monotônica, pico precontato, queda a zero no contato, nenhuma elevação no modo reduzido.")
print("Interface v143: fichas T1, Ramen antes/depois de ataque e cooldown, alvo rival das sombras, ficha DEF/escudo/buff/bloqueio, 6 textos de impacto.")
''',prepare=data_only)

from fixture_r6 import prefix

def slot_only(name,code):
    # The slot creates no effect parts besides the existing invisible ring.
    if name=='SlotFeedback' or name=='Marcadores':
        code=code.replace('local F=require("./Figuras")','''local F={}
function F.part(parent,name,size,pose,color)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=pose;p.Color=color
 p.CanQuery=false;p.CanCollide=false;p.CanTouch=false;p.Parent=parent;return p
end''')
    return code

print(run_luau(r'''
local S=require("./SlotFeedback")
local pad=Instance.new("Part");pad.CFrame=CFrame.identity
local marker=S.make(pad)
assert(not marker.status.Enabled and not marker.gui.Enabled)
S.effects(marker,4,2,true)
assert(marker.status.Enabled and marker.badges.shield.Text=="ESC 4" and marker.badges.shield.Visible)
assert(marker.badges.buff.Text=="+2 ATK" and marker.badges.block.Visible)
assert(not marker.outer.CanQuery and not marker.status.Active)
S.set(marker,true,true,false,false)
assert(marker.gui.Enabled and marker.status.Enabled,"Seleção não substitui estado")
S.effects(marker,0,0,false)
assert(not marker.status.Enabled and marker.gui.Enabled)
for _,badge in pairs(marker.badges) do assert(not badge.Visible and badge.Text=="") end
S.set(marker,false,false,false,false)
assert(not marker.gui.Enabled)
print("Selos de status suspensos: três simultâneos, não interferem no raycast, seleção coexistente, remoção completa.")
''',cli='lune',prefix=prefix+'\nlocal UDim2,UDim=rb.UDim2,rb.UDim\n',prepare=slot_only,capture=True))
