"""Verifica o conteúdo entregue ao painel sem substituir a consulta real das regras."""
from offline import run_luau

def data_only(name,code):
    if name!='Inspecao': return code
    methods=code[code.index('function I.card'):]
    start=code.index('local T=require')
    code=code[start:code.index('function I.stats')]
    code=code.replace('local Portrait=require("./Retrato3D")','')
    return code+'local function show(root,a) return a end\n'+methods

run_luau('''
local I=require("./Inspecao")
local D=require("./CardCatalog").cards
local R=require("./Regras")
local g=R.new(require("./Config").make("Arena"))
require("./CenarioLocal").prepare(g)
local function nop() end
local function info(lane,owner)
 return assert(I.open(nil,g,owner or 1,lane,1,nop,nop))
end
local function act(a) assert(R.apply(g,g.turn,g.rev,a)) end
local b=info(1)
assert(b.status=="Especial pronto" and b.ability:find("2/2") and table.find(b.actions,"banish"))
assert(#info(1,2).actions==0)
assert(table.concat(info(22).actions)=="support")
assert(table.concat(info(19).actions,",")=="attack,support")
local player=g.players[1]
for _,id in player.hand do
 local hand=I.card(nil,id,1.56,nop)
 assert(hand.hp==D[id].pv and hand.phase==1.56 and hand.hand and hand.status=="Na mão")
end
g.serial+=1
player.field[2]={lane=2,id="Rei@2:1",born=1,acted=0,owner=1,pv=3,uid=g.serial}
local rei=info(2)
assert(D[rei.id].category=="Ofensiva" and D[rei.id].world==2 and rei.hp==3)
assert(rei.ability=="A primeira tropa protege a faixa." and rei.ready and rei.status=="Pronta para agir")
assert(table.concat(rei.actions)=="attack")
act({kind="banish",lane=1,target=19,targetOwner=2})
assert(info(19,2).status=="Banida até a rodada 14" and #info(19,2).actions==0)
act({kind="transform",lane=7})
local form=info(7)
assert(form.id=="FormaShukaku" and form.hp==14 and #form.actions==0 and form.ability:find("Transformada"))
assert(not table.find(player.hand,form.id))
act({kind="endTurn"});act({kind="endTurn"})
assert(table.concat(info(7).actions)=="attack")
print("Conteúdo de 14 fichas da mão, Rei, rival, dois suportes, especial, banimento e inspeção de Shukaku antes e depois de passar.")
''',prepare=data_only)
