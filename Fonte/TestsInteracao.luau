--!strict
-- Executar no Studio: require(pasta.TestsInteracao).run()
local R=require(script.Parent.Regras)
local Config=require(script.Parent.Config)
local A=require(script.Parent.Alvos)
local function run():{string}
 local g=R.new(Config.make("Arena"))
 for actor=1,2 do
  local offered=g.players[actor].offered
  assert(R.selectWorlds(g,actor,g.rev,offered[1],offered[2],"Meteoro"))
 end
 g.round=2
 local p,e=g.players[1],g.players[2]
 p.field[1]={id="Akari@1:1",owner=1,lane=1,pv=2,born=1,acted=0,farmed=0}
 e.field[2]={id="Goro@1:1",owner=2,lane=2,pv=6,born=1,acted=0,farmed=0}
 e.field[3]={id="Goro@1:1",owner=2,lane=3,pv=6,born=1,acted=0,farmed=0}
 local state=A.new();local rev=g.rev
 assert(not A.choose(state,g,1,1,3) and state.target==0)
 assert(not A.choose(state,g,1,1,2) and state.target==2 and g.rev==rev and e.field[2].pv==6)
 assert(A.choose(state,g,1,1,2))
 assert(R.apply(g,1,rev,{kind="attack",lane=1,target=2}))
 assert(e.field[2].pv==2 and not R.ready(g,p.field[1]))
 assert(not R.apply(g,1,rev,{kind="attack",lane=1,target=2}))
 assert(not A.choose(state,g,1,1,2))
 p.field[1].acted=0;e.field[2]=nil;e.field[3]=nil
 state=A.new();assert(not A.choose(state,g,1,1,1))
 assert(not A.choose(state,g,1,1,2) and state.target==2)
 g.rev+=1;assert(not A.choose(state,g,1,1,2))
 assert(A.choose(state,g,1,1,2))
 local attacker=p.field[1];attacker.id="FormaShukaku";attacker.uid=21
 for _,i in ipairs({1,4,7}) do
  e.field[i]={uid=22+i,id="Goro@1:1",owner=2,lane=i,pv=6,born=1,acted=0,farmed=0}
 end
 local double=A.begin(g,1,1,"attack")
 assert(double.need==2 and not A.toggle(double,g,1,2,1) and not A.action(double,g,1))
 assert(not A.toggle(double,g,1,2,4) and A.action(double,g,1))
 assert(not A.toggle(double,g,1,2,1) and #double.selected==1 and not A.action(double,g,1))
 assert(not A.toggle(double,g,1,2,7))
 local pair=assert(A.action(double,g,1))
 assert(pair.target==4 and pair.target2==7 and pair.uid==21 and pair.uid2==29)
 e.field[7].uid=30
 assert(not A.action(double,g,1))
 g.rev+=1;assert(not A.toggle(double,g,1,2,4) and #double.selected==0)
 attacker.id="Akari@2:4";attacker.charge=2
 p.field[2]={uid=37,id="Akari@2:1",owner=1,lane=2,pv=3,born=1,acted=0,farmed=0}
 local special=A.begin(g,1,1,"banish")
 assert(not A.toggle(special,g,1,1,2))
 local ban=assert(A.action(special,g,1))
 assert(ban.ally and ban.targetOwner==1 and ban.targetUid==37)
 assert(not A.toggle(special,g,1,1,2) and not A.action(special,g,1) and attacker.charge==2)
 return {"Dupla desmarcável invalidada por troca de UID ou revisão","Banimento aliado exige confirmação e preserva carga ao cancelar","Proteção de fileira e dois cliques sem dano antecipado","Ataque consumido e revisão antiga recusada","Troca de alvo direto e revisão invalidam a confirmação"}
end
return {run=run}
